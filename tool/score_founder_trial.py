"""Score Build 20 observations offline; never infer product acceptance."""

import argparse
import csv
import json
import math
from pathlib import Path
from statistics import median


FIELDS = (
    "attempt", "saved_reminder_usable", "name_correct", "date_correct",
    "value_correct", "actions", "seconds", "typed", "reopened",
    "delivered", "tap_opened", "redeemed",
)
FLAGS = FIELDS[1:5] + FIELDS[7:]


def score(rows):
    if not rows:
        raise ValueError("Record at least one attempted capture.")
    seen = set()
    for line, row in enumerate(rows, 2):
        attempt = (row.get("attempt") or "").strip()
        if not attempt or attempt in seen:
            raise ValueError(f"Row {line}: attempt must be unique and non-empty.")
        seen.add(attempt)
        for field in FLAGS:
            if row.get(field) not in {"yes", "no", "unknown"}:
                raise ValueError(f"Row {line}: {field} must be yes, no or unknown.")
        for field, convert in (("actions", int), ("seconds", float)):
            try:
                value = convert(row[field]) if row.get(field) else None
                if value is not None and (not math.isfinite(value) or value < 0):
                    raise ValueError()
            except (ValueError, OverflowError):
                raise ValueError(f"Row {line}: invalid {field}.") from None
            row[field] = value
        if row["tap_opened"] == "yes" and row["delivered"] != "yes":
            raise ValueError(f"Row {line}: successful tap requires observed delivery.")

    total = len(rows)
    completed = [row for row in rows if row["saved_reminder_usable"] == "yes"]

    def rate(count, denominator=total):
        return {"n": count, "of": denominator, "rate": count / denominator}

    def measures(group):
        result = {}
        for field in ("actions", "seconds"):
            values = [row[field] for row in group if row[field] is not None]
            result[field] = {
                "median": median(values) if values else None,
                "observed": len(values),
                "of": len(group),
            }
        return result

    accuracy = {field: rate(sum(row[field] == "yes" for row in rows))
                for field in FIELDS[2:5]}
    accuracy["combined"] = rate(sum(r["n"] for r in accuracy.values()), total * 3)
    all_measures = measures(rows)
    capture = rate(len(completed))
    no_typing = rate(sum(row["typed"] == "no" for row in rows))

    def within(field, target):
        result = all_measures[field]
        if result["observed"] != total:
            return "pending"
        return "met" if result["median"] <= target else "missed"

    def meets(result, target):
        return "met" if result["rate"] >= target else "missed"

    return {
        "attempts": total,
        "capture": capture,
        "initial_field_accuracy": accuracy,
        "no_typing": no_typing,
        "all_attempts": all_measures,
        "completed_attempts": measures(completed),
        "observations": {
            field: {status: sum(row[field] == status for row in rows)
                    for status in ("yes", "no", "unknown")}
            for field in FIELDS[8:]
        },
        "targets": {
            "capture_90_percent": meets(capture, .9),
            "each_and_combined_accuracy_90_percent": (
                "met" if all(r["rate"] >= .9 for r in accuracy.values()) else "missed"
            ),
            "median_actions_at_most_3": within("actions", 3),
            "median_seconds_at_most_15": within("seconds", 15),
            "no_typing_80_percent_minimum": meets(no_typing, .8),
            "no_typing_90_percent_target": meets(no_typing, .9),
        },
        "same_attempt_end_to_end_observed": sum(
            all(row[field] == "yes" for field in ("saved_reminder_usable", *FIELDS[8:]))
            for row in rows
        ),
        "founder_acceptance": "requires human review of real-device evidence",
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("csv_file", nargs="?", type=Path)
    parser.add_argument("--header", action="store_true")
    args = parser.parse_args()
    if args.header:
        print(",".join(FIELDS))
        return
    if not args.csv_file:
        parser.error("provide an observation CSV or use --header")
    try:
        with args.csv_file.open(encoding="utf-8-sig", newline="") as handle:
            reader = csv.DictReader(handle)
            if not set(FIELDS).issubset(reader.fieldnames or []):
                raise ValueError("Missing required CSV columns; see --header.")
            report = score(list(reader))
    except (OSError, ValueError, csv.Error) as error:
        parser.error(str(error))
    print(json.dumps(report, indent=2))


if __name__ == "__main__":
    main()

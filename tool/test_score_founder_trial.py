import unittest

from tool.score_founder_trial import FIELDS, score


def attempt(number="1", **overrides):
    row = dict.fromkeys(FIELDS, "yes")
    row.update(attempt=number, actions="3", seconds="15", typed="no")
    row.update(overrides)
    return row


class FounderTrialScoreTest(unittest.TestCase):
    def test_abandoned_attempt_stays_in_rate_denominators(self):
        abandoned = dict.fromkeys(FIELDS, "unknown")
        abandoned.update(attempt="2", actions="", seconds="")
        result = score([attempt(), abandoned])
        self.assertEqual(result["capture"]["rate"], .5)
        self.assertEqual(result["initial_field_accuracy"]["combined"]["rate"], .5)
        self.assertEqual(result["no_typing"]["rate"], .5)
        self.assertEqual(result["all_attempts"]["seconds"]["observed"], 1)
        self.assertEqual(result["targets"]["median_seconds_at_most_15"], "pending")
        self.assertEqual(result["completed_attempts"]["seconds"]["median"], 15)

    def test_pending_reminder_does_not_establish_delivery_or_redemption(self):
        result = score([attempt(delivered="unknown", tap_opened="unknown",
                                redeemed="unknown")])
        self.assertEqual(result["capture"]["rate"], 1)
        self.assertEqual(result["observations"]["delivered"]["unknown"], 1)
        self.assertEqual(result["same_attempt_end_to_end_observed"], 0)

    def test_end_to_end_cannot_combine_different_coupons(self):
        one = attempt(redeemed="unknown")
        two = attempt("2", delivered="unknown", tap_opened="unknown")
        self.assertEqual(score([one, two])["same_attempt_end_to_end_observed"], 0)
        self.assertEqual(score([attempt()])["same_attempt_end_to_end_observed"], 1)

    def test_thresholds_are_inclusive(self):
        rows = [attempt(str(n)) for n in range(9)]
        rows.append(attempt("9", saved_reminder_usable="no", name_correct="no",
                            date_correct="no", value_correct="no", typed="yes"))
        self.assertEqual(set(score(rows)["targets"].values()), {"met"})

    def test_invalid_observations_are_rejected(self):
        for rows in ([], [attempt(), attempt()], [attempt(seconds="NaN")],
                     [attempt(actions="-1")], [attempt(typed="")],
                     [attempt(delivered="no")], [attempt(attempt=None)]):
            with self.subTest(rows=rows), self.assertRaises(ValueError):
                score(rows)

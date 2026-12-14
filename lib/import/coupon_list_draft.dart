import 'coupon_import_models.dart';
import 'coupon_parser.dart';

/// Local, single-column coupon lists with repeated exchange-coupon badges.
/// Do not apply this layout to flyers, grids, or unpositioned OCR.
class CouponListDraft {
  const CouponListDraft({
    required this.title,
    required this.value,
    required this.claimBy,
    required this.useBy,
    required this.claimed,
  });

  final String title;
  final String value;
  final DateTime? claimBy;
  final DateTime? useBy;
  final bool? claimed;

  static List<CouponListDraft> fromPage(OcrPageResult page) {
    if (!page.succeeded || page.sourceType != ImportSourceType.image) return [];
    String compact(String text) => text.replaceAll(RegExp(r'\s'), '');
    final lines = page.positionedLines.toList()
      ..sort((a, b) => a.centerY.compareTo(b.centerY));
    final markers = lines.where((line) => compact(line.text) == '兌換券').toList();
    if (markers.length < 2 ||
        markers.any((m) => (m.left - markers.first.left).abs() > .035)) {
      return [];
    }
    for (var i = 1; i < markers.length; i++) {
      if (markers[i].top - markers[i - 1].top < .06) return [];
    }
    final claimLabel = RegExp(r'^領取(?:期限|截止)');
    final useLabel = RegExp(r'^(?:使用期限|兌換期限|有效期限|到期日)');
    final bodyLabel = RegExp(r'^(?:限時限量|還剩|剩餘|領取期限|領取截止|使用期限|兌換期限|有效期限|到期日)');
    final valuePattern = RegExp(
      r'買[一二三四五六七八九十\d]+送[一二三四五六七八九十\d]+|(?:單杯|\d+杯)\d+(?:\.\d+)?元|(?:折抵|現折)\d+元|\d+(?:\.\d+)?%OFF|\d(?:\.\d+)?折',
      caseSensitive: false,
    );
    DateTime? dateFor(List<String> body, RegExp label) {
      final dates = <DateTime>{};
      for (final line in body.where(label.hasMatch)) {
        final parsed = const CouponParser().parseDates(line);
        if (parsed.isAmbiguous) return null;
        if (parsed.selected case final date?) dates.add(date);
      }
      return dates.length == 1 ? dates.single : null;
    }

    final result = <CouponListDraft>[];
    var claimAnchoredCards = 0;
    for (var i = 0; i < markers.length; i++) {
      final marker = markers[i];
      final end = i + 1 < markers.length ? markers[i + 1].top : 1.0;
      final card = lines.where(
        (line) => line.centerY > marker.bottom && line.centerY < end,
      );
      final body = card
          .where((line) => (line.left - marker.left).abs() <= .045)
          .map((line) => compact(line.text))
          .where((line) => line.isNotEmpty)
          .toList();
      if (body.any(claimLabel.hasMatch)) claimAnchoredCards++;
      final title = body
          .takeWhile((line) => !bodyLabel.hasMatch(line))
          .take(2)
          .join();
      final match = valuePattern.firstMatch(title);
      final suffix = match == null ? '' : title.substring(match.end);
      final value = match == null ? '' : (match.group(0)! + suffix);
      final status = card
          .where((line) => line.left > marker.right + .20)
          .map((line) => compact(line.text))
          .join();
      result.add(
        CouponListDraft(
          title: title,
          value: value,
          claimBy: dateFor(body, claimLabel),
          useBy: dateFor(body, useLabel),
          claimed: status.contains('已領取')
              ? true
              : status.contains('立即領券')
              ? false
              : null,
        ),
      );
    }
    return claimAnchoredCards >= 2 ? result : [];
  }
}

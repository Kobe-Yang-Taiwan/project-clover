import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_clover/import/coupon_import_models.dart';
import 'package:project_clover/import/coupon_list_draft.dart';
import 'package:project_clover/import/critical_draft_screen.dart';
import 'package:project_clover/models/offer_store.dart';

import 'critical_draft_test.dart' as support;

// Hand-transcribed text and normalized approximate layout from Founder
// screenshots. This is not a replay of Android ML Kit output.
OcrPageResult couponListPage({int year = 2026, bool includeUseDate = false}) {
  final lines = <OcrTextLine>[];
  void add(String text, double y, {double x = .32, double right = .73}) {
    lines.add(
      OcrTextLine(text: text, left: x, right: right, top: y, bottom: y + .014),
    );
  }

  add('全家優惠券', .065, x: .07);
  for (var i = 0; i < 4; i++) {
    final y = .145 + i * .195;
    add('兌換券', y, right: .43);
    add(
      ['飛壘棒棒糖葡萄口味買1', '現煮茶醇奶茶2杯69元(限', '金桔揪喝檸單杯49元', '經典冰磚拿鐵單杯49元'][i],
      y + .031,
    );
    if (i < 2) add(i == 0 ? '送1' : '店)', y + .051);
    add('115/12/14-12/20 原價55元', y + .035, x: .08, right: .28);
    add(i == 1 ? '已領取' : '立即領券', y + .065, x: .80, right: .91);
    add('限時限量優惠券立即領取', y + .074);
    add('還剩 3,220 張', y + .095);
    add('領取期限：$year/12/${i == 0 ? 18 : 16}', y + .116);
    if (includeUseDate && i == 1) {
      add('使用期限：$year/12/20', y + .14);
    }
  }
  return OcrPageResult(
    sourceType: ImportSourceType.image,
    pageNumber: null,
    text: '',
    lines: lines.map((line) => line.text).toList(),
    positionedLines: lines.reversed.toList(),
    succeeded: true,
    duration: Duration.zero,
  );
}

void main() {
  testWidgets(
    'four verified rows persist together and reminder retry cannot re-save',
    (tester) async {
      final storage = support.SerializedStorage()..fail = true;
      final store = OfferStore(initialOffers: [], storage: storage);
      final reminders = support.TestReminders()..allowed = false;
      await tester.pumpWidget(
        MaterialApp(
          home: CriticalDraftScreen(
            path: '/fixture/list.png',
            service: _ListService(includeUseDate: true),
            store: store,
            reminders: reminders,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final save = find.text('確認並儲存 4 筆');
      await tester.scrollUntilVisible(
        save,
        350,
        scrollable: find
            .descendant(
              of: find.byType(ListView),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(store.allOffers, isEmpty);
      expect(reminders.pending, isEmpty);
      storage.fail = false;
      await tester.ensureVisible(save);
      await tester.tap(save);
      await tester.pumpAndSettle();
      final offers = (await storage.loadOffers())!;
      expect(offers, hasLength(4));
      expect(
        offers.singleWhere((offer) => !offer.isClaimReminder).expiresAt.day,
        20,
      );
      reminders.allowed = true;
      await tester.tap(find.text('重新確認提醒'));
      await tester.pumpAndSettle();
      expect(reminders.pending, hasLength(4));
      expect(store.allOffers, hasLength(4));
    },
  );
  testWidgets(
    'screenshot enters batch review and saves all selected in one write',
    (tester) async {
      final store = OfferStore(initialOffers: []);
      final reminders = support.TestReminders();
      await tester.pumpWidget(
        MaterialApp(
          home: CriticalDraftScreen(
            path: '/fixture/list.png',
            service: _ListService(),
            store: store,
            reminders: reminders,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('確認多筆優惠'), findsOneWidget);
      Future<void> tapSave(String label) async {
        final button = find.text(label);
        await tester.scrollUntilVisible(
          button,
          350,
          scrollable: find
              .descendant(
                of: find.byType(ListView),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        await tester.tap(button);
        await tester.pumpAndSettle();
      }

      await tapSave('確認並儲存 4 筆');
      expect(store.allOffers, isEmpty);
      expect(find.textContaining('請確認第 2 筆'), findsOneWidget);
      final claimed = find.widgetWithText(CheckboxListTile, '第 2 筆 · 已領取');
      await tester.scrollUntilVisible(
        claimed,
        -300,
        scrollable: find
            .descendant(
              of: find.byType(ListView),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await Scrollable.ensureVisible(tester.element(claimed), alignment: .5);
      await tester.pumpAndSettle();
      await tester.tap(claimed.hitTestable());
      await tester.pumpAndSettle();
      await tapSave('確認並儲存 3 筆');
      expect(store.allOffers, hasLength(3));
      expect(store.allOffers.every((offer) => offer.isClaimReminder), isTrue);
      expect(reminders.pending, hasLength(3));
    },
  );
  test(
    'lists four visual cards in order, not status or thumbnail fragments',
    () {
      final drafts = CouponListDraft.fromPage(couponListPage());
      expect(drafts.map((draft) => draft.title), [
        '飛壘棒棒糖葡萄口味買1送1',
        '現煮茶醇奶茶2杯69元(限店)',
        '金桔揪喝檸單杯49元',
        '經典冰磚拿鐵單杯49元',
      ]);
      expect(drafts.map((draft) => draft.value), [
        '買1送1',
        '2杯69元(限店)',
        '單杯49元',
        '單杯49元',
      ]);
      expect(drafts.map((draft) => draft.claimBy?.day), [18, 16, 16, 16]);
      expect(drafts.every((draft) => draft.useBy == null), isTrue);
      expect(drafts.map((draft) => draft.claimed), [false, true, false, false]);
    },
  );

  test('plain OCR without coordinates does not guess card ownership', () {
    const page = OcrPageResult(
      sourceType: ImportSourceType.image,
      pageNumber: null,
      text: '',
      lines: ['兌換券', '咖啡', '兌換券', '奶茶'],
      succeeded: true,
      duration: Duration.zero,
    );
    expect(CouponListDraft.fromPage(page), isEmpty);
  });
}

class _ListService extends support.DraftImportService {
  _ListService({this.includeUseDate = false});
  final bool includeUseDate;

  @override
  Future<OcrPageResult> recognizeImage(String path) async => couponListPage(
    year: DateTime.now().year + 1,
    includeUseDate: includeUseDate,
  );
}

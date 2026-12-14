import 'package:flutter/material.dart';

import '../models/offer.dart';
import '../models/offer_store.dart';
import '../offer_reminder_service.dart';
import 'coupon_list_draft.dart';
import 'critical_draft.dart';

class CouponListReview extends StatefulWidget {
  const CouponListReview({
    super.key,
    required this.drafts,
    required this.store,
    required this.reminders,
  });

  final List<CouponListDraft> drafts;
  final OfferStore store;
  final OfferReminderScheduler reminders;

  @override
  State<CouponListReview> createState() => _CouponListReviewState();
}

class _ReviewRow {
  _ReviewRow(this.draft, DateTime today)
    : name = TextEditingController(text: draft.title),
      value = TextEditingController(text: draft.value) {
    if (draft.useBy case final date? when !date.isBefore(today)) {
      this.date = date;
    } else if (draft.useBy == null && draft.claimed == false) {
      final claim = draft.claimBy;
      if (claim != null && !claim.isBefore(today)) {
        date = claim;
        claimReminder = true;
      }
    }
  }
  final CouponListDraft draft;
  final TextEditingController name;
  final TextEditingController value;
  bool selected = true;
  bool claimReminder = false;
  DateTime? date;
}

class _CouponListReviewState extends State<CouponListReview> {
  late final _rows = widget.drafts
      .map((draft) => _ReviewRow(draft, DateUtils.dateOnly(DateTime.now())))
      .toList();
  List<Offer> _saved = const [];
  bool _busy = false;
  bool _verified = false;
  String? _message;

  @override
  void dispose() {
    for (final row in _rows) {
      row.name.dispose();
      row.value.dispose();
    }
    super.dispose();
  }

  Future<void> _chooseDate(_ReviewRow row) async {
    final today = DateUtils.dateOnly(DateTime.now());
    final last = DateTime(today.year + 10, 12, 31);
    final date = await showDatePicker(
      context: context,
      firstDate: today,
      lastDate: last,
      initialDate:
          row.date != null &&
              !row.date!.isBefore(today) &&
              !row.date!.isAfter(last)
          ? row.date
          : today,
    );
    if (mounted && date != null) {
      setState(() {
        row.date = date;
        row.claimReminder = false;
      });
    }
  }

  Future<void> _schedule() async {
    try {
      final scheduler = widget.reminders;
      if (await scheduler.permissionState() !=
              NotificationPermissionState.granted &&
          !await scheduler.requestPermission()) {
        _message = '優惠已儲存；請允許通知後再確認提醒。';
        return;
      }
      await scheduler.sync(widget.store.activeOffers);
      var pending = 0;
      if (scheduler is OfferReminderInspector) {
        final inspector = scheduler as OfferReminderInspector;
        for (final offer in _saved) {
          if (await inspector.hasPendingReminder(offer.id)) pending++;
        }
      }
      _verified = pending == _saved.length;
      _message = '系統待發提醒已確認：$pending／${_saved.length} 筆。';
    } catch (_) {
      _message = '優惠已儲存；提醒建立失敗，可以重新確認提醒。';
    }
  }

  Future<void> _save() async {
    if (_busy || _saved.isNotEmpty) return;
    final rows = _rows.where((row) => row.selected).toList();
    if (rows.isEmpty) return;
    final now = DateTime.now();
    final data = <NewOfferData>[];
    for (final row in rows) {
      final date = row.date;
      final name = row.name.text.trim();
      final value = row.value.text.trim();
      if (date == null ||
          name.isEmpty ||
          value.isEmpty ||
          DateTime(
            date.year,
            date.month,
            date.day,
            23,
            59,
          ).isBefore(now.add(const Duration(minutes: 2)))) {
        final index = _rows.indexOf(row) + 1;
        setState(() => _message = '請確認第 $index 筆的名稱、優惠內容與有效日期，或取消勾選。');
        return;
      }
      final reminder = criticalDraftReminderTime(date, now);
      data.add(
        NewOfferData(
          name: name,
          expiresAt: date,
          source: row.claimReminder ? Offer.claimReminderSource : '截圖匯入',
          note: row.claimReminder
              ? '$value\n領取期限：${draftDate(date)}；使用到期日未由此日期推定。'
              : value,
          reminderEnabled: true,
          reminderDaysBefore: date
              .difference(DateUtils.dateOnly(reminder))
              .inDays,
          reminderHour: reminder.hour,
          reminderMinute: reminder.minute,
        ),
      );
    }
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      _saved = await widget.store.addOffers(data);
      await _schedule();
    } catch (_) {
      _message = '批次儲存失敗，沒有新增優惠；請重試。';
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final count = _rows.where((row) => row.selected).length;
    return PopScope(
      canPop: !_busy,
      child: Scaffold(
        appBar: AppBar(title: const Text('確認多筆優惠')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (_saved.isEmpty) ...[
              Text('從這張截圖找到 ${_rows.length} 筆優惠。可取消勾選不想保留的項目。圖片只在本機處理。'),
              const Text('未領取的券可先設領取提醒；已領取的券請核對原券使用到期日。Clover 不會代領或核銷。'),
              for (final (index, row) in _rows.indexed)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            '第 ${index + 1} 筆 · ${switch (row.draft.claimed) {
                              true => '已領取',
                              false => '待領取',
                              null => '領取狀態未確認',
                            }}',
                          ),
                          value: row.selected,
                          onChanged: _busy
                              ? null
                              : (value) => setState(
                                  () => row.selected = value ?? false,
                                ),
                        ),
                        if (row.selected) ...[
                          TextField(
                            controller: row.name,
                            enabled: !_busy,
                            decoration: const InputDecoration(
                              labelText: '優惠名稱',
                            ),
                          ),
                          TextField(
                            controller: row.value,
                            enabled: !_busy,
                            decoration: const InputDecoration(
                              labelText: '優惠內容',
                            ),
                          ),
                          if (row.draft.claimBy case final claim?)
                            Text('畫面上的領取期限：${draftDate(claim)}'),
                          Text(
                            row.claimReminder
                                ? '以領取期限建立待領取提醒'
                                : row.date == null
                                ? '使用到期日未確認'
                                : '使用到期日：${draftDate(row.date!)}',
                          ),
                          OutlinedButton(
                            onPressed: _busy ? null : () => _chooseDate(row),
                            child: const Text('選擇使用到期日'),
                          ),
                        ] else
                          Text(row.name.text),
                      ],
                    ),
                  ),
                ),
              FilledButton(
                onPressed: _busy || count == 0 ? null : _save,
                child: Text(_busy ? '儲存中…' : '確認並儲存 $count 筆'),
              ),
            ] else ...[
              Text('已儲存 ${_saved.length} 筆優惠'),
              if (!_verified)
                OutlinedButton(
                  onPressed: _busy
                      ? null
                      : () async {
                          setState(() => _busy = true);
                          await _schedule();
                          if (mounted) setState(() => _busy = false);
                        },
                  child: const Text('重新確認提醒'),
                ),
              FilledButton(
                onPressed: _busy ? null : () => Navigator.pop(context),
                child: const Text('完成'),
              ),
            ],
            if (_message != null) Text(_message!),
          ],
        ),
      ),
    );
  }
}

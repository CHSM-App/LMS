import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_tokens.g.dart';

/// Small calendar dialog: tap a day for one date, or tap a second day for a range. Returns null when cancelled.
/// Tap the month title to jump by month, tap the year to jump by year.
Future<DateTimeRange?> showDateRangeDialog(BuildContext context, {DateTimeRange? initial}) =>
    showDialog<DateTimeRange>(context: context, builder: (_) => _DateRangeDialog(initial: initial));

/// The same dialog for one date (used by the class form). Days before [firstDate] cannot be picked.
Future<DateTime?> showDateDialog(BuildContext context, {DateTime? initial, DateTime? firstDate}) async {
  final r = await showDialog<DateTimeRange>(
    context: context,
    builder: (_) => _DateRangeDialog(initial: initial == null ? null : DateTimeRange(start: DateUtils.dateOnly(initial), end: DateUtils.dateOnly(initial)), single: true, firstDate: firstDate),
  );
  return r?.start;
}

enum _View { days, months, years }

class _DateRangeDialog extends StatefulWidget {
  const _DateRangeDialog({this.initial, this.single = false, this.firstDate});
  final DateTimeRange? initial;
  final bool single;
  final DateTime? firstDate;

  @override
  State<_DateRangeDialog> createState() => _DateRangeDialogState();
}

class _DateRangeDialogState extends State<_DateRangeDialog> {
  late DateTime _month;
  DateTime? _start;
  DateTime? _end;
  _View _view = _View.days;
  late int _yearPage; // first year of the 12-year grid

  @override
  void initState() {
    super.initState();
    _start = widget.initial?.start;
    _end = widget.initial?.end;
    final base = _start ?? DateTime.now();
    _month = DateTime(base.year, base.month);
    _yearPage = _month.year - 4;
  }

  void _tap(DateTime d) => setState(() {
        if (widget.single) {
          _start = d;
          _end = null;
        } else if (_start == null || _end != null) {
          _start = d;
          _end = null;
        } else if (d.isBefore(_start!)) {
          _end = _start;
          _start = d;
        } else {
          _end = d;
        }
      });

  bool _inRange(DateTime d) => _start != null && !d.isBefore(_start!) && !d.isAfter(_end ?? _start!);

  void _step(int delta) => setState(() {
        switch (_view) {
          case _View.days:
            _month = DateTime(_month.year, _month.month + delta);
          case _View.months:
            _month = DateTime(_month.year + delta, _month.month);
          case _View.years:
            _yearPage += delta * 12;
        }
      });

  @override
  Widget build(BuildContext context) {
    final loc = Localizations.localeOf(context).toString();
    final ml = MaterialLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final f = widget.single ? DateFormat.yMMMEd(loc) : DateFormat.MMMd(loc);
    final summary = _start == null ? '—' : (_end == null || _end == _start ? f.format(_start!) : '${f.format(_start!)} – ${f.format(_end!)}');
    final titleStyle = text.titleSmall?.copyWith(fontWeight: FontWeight.w700, color: AppTokens.heading);

    // Month title and year are separate tap targets, with a small arrow so they read as buttons.
    Widget chip(String label, VoidCallback onTap, {bool open = false}) => InkWell(
          borderRadius: BorderRadius.circular(AppTokens.radiusPill),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppTokens.spaceS2, vertical: 6),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Text(label, style: titleStyle),
              Icon(open ? Icons.arrow_drop_up_rounded : Icons.arrow_drop_down_rounded, color: AppTokens.heading),
            ]),
          ),
        );

    final Widget title = switch (_view) {
      _View.days => Row(mainAxisAlignment: MainAxisAlignment.center, mainAxisSize: MainAxisSize.min, children: [
          chip(DateFormat.MMMM(loc).format(_month), () => setState(() => _view = _View.months)),
          chip('${_month.year}', () => setState(() {
                _yearPage = _month.year - 4;
                _view = _View.years;
              })),
        ]),
      _View.months => chip('${_month.year}', () => setState(() {
            _yearPage = _month.year - 4;
            _view = _View.years;
          }), open: true),
      _View.years => chip('$_yearPage – ${_yearPage + 11}', () => setState(() => _view = _View.days), open: true),
    };

    Widget tile(String label, bool selected, VoidCallback onTap) => GestureDetector(
          onTap: onTap,
          child: Container(
            alignment: Alignment.center,
            margin: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: selected ? AppTokens.actionPrimary : AppTokens.brandIce,
              borderRadius: BorderRadius.circular(AppTokens.radiusMd),
            ),
            child: Text(label, style: TextStyle(fontWeight: FontWeight.w600, color: selected ? AppTokens.actionPrimaryText : AppTokens.text)),
          ),
        );

    Widget body() {
      switch (_view) {
        case _View.months:
          return GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            childAspectRatio: 1.9,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              for (var m = 1; m <= 12; m++)
                tile(DateFormat.MMM(loc).format(DateTime(2023, m)), m == _month.month, () => setState(() {
                      _month = DateTime(_month.year, m);
                      _view = _View.days;
                    })),
            ],
          );
        case _View.years:
          return GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            childAspectRatio: 1.9,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              for (var y = _yearPage; y < _yearPage + 12; y++)
                tile('$y', y == _month.year, () => setState(() {
                      _month = DateTime(y, _month.month);
                      _view = _View.months;
                    })),
            ],
          );
        case _View.days:
          final lead = DateTime(_month.year, _month.month, 1).weekday % 7; // Sunday first
          final days = DateUtils.getDaysInMonth(_month.year, _month.month);
          final today = DateUtils.dateOnly(DateTime.now());
          Widget cell(int day) {
            final d = DateTime(_month.year, _month.month, day);
            final edge = d == _start || d == _end;
            final mid = _inRange(d) && !edge;
            final off = widget.firstDate != null && d.isBefore(DateUtils.dateOnly(widget.firstDate!));
            if (off) return Center(child: Text('$day', style: const TextStyle(fontSize: AppTokens.textSm, color: AppTokens.textDisabled)));
            return GestureDetector(
              onTap: () => _tap(d),
              child: Container(
                margin: EdgeInsets.symmetric(vertical: 2, horizontal: mid ? 0 : 2),
                decoration: BoxDecoration(
                  color: edge ? AppTokens.actionPrimary : (mid ? AppTokens.brandIce : null),
                  borderRadius: BorderRadius.circular(mid ? 0 : AppTokens.radiusPill),
                  border: d == today && !edge ? Border.all(color: AppTokens.actionPrimary) : null,
                ),
                alignment: Alignment.center,
                child: Text('$day', style: TextStyle(fontSize: AppTokens.textSm, fontWeight: FontWeight.w600, color: edge ? AppTokens.actionPrimaryText : AppTokens.text)),
              ),
            );
          }

          return Column(mainAxisSize: MainAxisSize.min, children: [
            Row(children: [
              for (var i = 0; i < 7; i++)
                Expanded(child: Center(child: Text(DateFormat.E(loc).format(DateTime(2023, 1, 1 + i)).characters.first, style: text.bodySmall?.copyWith(fontWeight: FontWeight.w700)))),
            ]),
            const SizedBox(height: 4),
            GridView.count(
              crossAxisCount: 7,
              shrinkWrap: true,
              childAspectRatio: 1.15,
              physics: const NeverScrollableScrollPhysics(),
              children: [for (var i = 0; i < lead; i++) const SizedBox.shrink(), for (var d = 1; d <= days; d++) cell(d)],
            ),
          ]);
      }
    }

    return Dialog(
      backgroundColor: AppTokens.surface,
      clipBehavior: Clip.antiAlias,
      insetPadding: const EdgeInsets.symmetric(horizontal: AppTokens.spaceS4, vertical: AppTokens.spaceS4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTokens.radiusLg)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 340),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Navy header: shows what is selected right now.
              Container(
                color: AppTokens.brandNavy,
                padding: const EdgeInsets.symmetric(horizontal: AppTokens.spaceS3, vertical: AppTokens.spaceS2),
                child: Row(children: [
                  const Icon(Icons.event_rounded, color: AppTokens.brandWhite, size: 20),
                  const SizedBox(width: AppTokens.spaceS2),
                  Text(summary, style: const TextStyle(color: AppTokens.brandWhite, fontSize: AppTokens.textMd, fontWeight: FontWeight.w700)),
                ]),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(AppTokens.spaceS2, AppTokens.spaceS1, AppTokens.spaceS2, AppTokens.spaceS1),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Row(children: [
                    IconButton(visualDensity: VisualDensity.compact, icon: const Icon(Icons.chevron_left_rounded), onPressed: () => _step(-1)),
                    Expanded(child: Center(child: title)),
                    IconButton(visualDensity: VisualDensity.compact, icon: const Icon(Icons.chevron_right_rounded), onPressed: () => _step(1)),
                  ]),
                  body(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(onPressed: () => Navigator.pop(context), child: Text(ml.cancelButtonLabel)),
                      FilledButton(
                        style: FilledButton.styleFrom(backgroundColor: AppTokens.actionPrimary, foregroundColor: AppTokens.actionPrimaryText),
                        onPressed: _start == null ? null : () => Navigator.pop(context, DateTimeRange(start: _start!, end: _end ?? _start!)),
                        child: Text(ml.okButtonLabel),
                      ),
                    ],
                  ),
                ]),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

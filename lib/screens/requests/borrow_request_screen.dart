import 'package:flutter/material.dart';
import '../../services/borrowbox_service.dart';
import '../../ui/borrowbox_ui.dart';

class BorrowRequestScreen extends StatefulWidget {
  const BorrowRequestScreen(
      {super.key, required this.itemId, required this.item});
  final String itemId;
  final Map<String, dynamic> item;
  @override
  State<BorrowRequestScreen> createState() => _BorrowRequestScreenState();
}

class _BorrowRequestScreenState extends State<BorrowRequestScreen> {
  DateTime? _start, _end;
  DateTime _visibleMonth = DateTime(DateTime.now().year, DateTime.now().month);
  final _message = TextEditingController();
  bool _busy = false;

  @override
  // Releases the request message controller when the screen closes.
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  // Selects or updates the start and return dates from a calendar tap.
  void _onDayTap(DateTime day) {
    setState(() {
      if (_start == null || (_start != null && _end != null)) {
        _start = day;
        _end = null;
      } else if (day.isBefore(_start!)) {
        _end = _start;
        _start = day;
      } else {
        _end = day;
      }
    });
  }

  // Validates the dates and submits a borrow request.
  Future<void> _send() async {
    if (_start == null || _end == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Choose both dates.')));
      return;
    }
    setState(() => _busy = true);
    try {
      await BorrowBoxService.instance.requestItem(
          itemId: widget.itemId,
          item: widget.item,
          start: _start!,
          end: _end!,
          message: _message.text);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Request sent to the owner.')));
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  // Builds the borrow request page with date selection and a message field.
  Widget build(BuildContext context) => ColorfulBackdrop(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(title: const Text('Borrow request')),
      body: ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
          children: [
            FadeSlideIn(
                child: SoftPanel(
                    gradient: BorrowBoxUi.heroGradient,
                    borderColor: Colors.transparent,
                    child: Row(children: [
                      Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(16)),
                          child: const Icon(Icons.handshake_outlined,
                              color: Colors.white, size: 26)),
                      const SizedBox(width: 13),
                      Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            Text(widget.item['name'] ?? 'Item',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 16.5)),
                            const SizedBox(height: 3),
                            Text(
                                'From ${widget.item['ownerName'] ?? 'a community member'}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style:
                                    const TextStyle(color: Color(0xFFE0FBF1))),
                          ])),
                    ]))),
            const SizedBox(height: 20),
            Text('Choose your dates',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            FadeSlideIn(
              delay: 60,
              child: SoftPanel(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    _InteractiveRangeCalendar(
                      month: _visibleMonth,
                      start: _start,
                      end: _end,
                      onPrevMonth: () => setState(() => _visibleMonth =
                          DateTime(_visibleMonth.year, _visibleMonth.month - 1)),
                      onNextMonth: () => setState(() => _visibleMonth =
                          DateTime(_visibleMonth.year, _visibleMonth.month + 1)),
                      onDayTap: _onDayTap,
                    ),
                    const Divider(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: _DateSummaryPill(
                            label: 'Pickup',
                            date: _start,
                            color: BorrowBoxUi.primary,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _DateSummaryPill(
                            label: 'Return',
                            date: _end,
                            color: BorrowBoxUi.secondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            FadeSlideIn(
              delay: 100,
              child: TextField(
                  controller: _message,
                  maxLines: 4,
                  decoration: const InputDecoration(
                      labelText: 'A note for the owner (optional)',
                      alignLabelWithHint: true)),
            ),
            const SizedBox(height: 22),
            FadeSlideIn(
              delay: 140,
              child: GradientButton(
                onPressed: _send,
                busy: _busy,
                icon: Icons.send_rounded,
                label: _busy ? 'Sending…' : 'Send request',
              ),
            ),
          ])),
      );
}

class _DateSummaryPill extends StatelessWidget {
  const _DateSummaryPill({
    required this.label,
    required this.date,
    required this.color,
  });
  final String label;
  final DateTime? date;
  final Color color;

  @override
  // Displays one selected date in the request summary.
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: TextStyle(
                    fontSize: 11, fontWeight: FontWeight.w700, color: color)),
            const SizedBox(height: 2),
            Text(
              date == null
                  ? 'Tap a date'
                  : date!.toLocal().toString().split(' ').first,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
            ),
          ],
        ),
      );
}

class _InteractiveRangeCalendar extends StatelessWidget {
  const _InteractiveRangeCalendar({
    required this.month,
    required this.start,
    required this.end,
    required this.onPrevMonth,
    required this.onNextMonth,
    required this.onDayTap,
  });

  final DateTime month;
  final DateTime? start;
  final DateTime? end;
  final VoidCallback onPrevMonth;
  final VoidCallback onNextMonth;
  final ValueChanged<DateTime> onDayTap;

  static const _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December'
  ];

  @override
  // Builds a month calendar that lets the user select a date range.
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final firstDay = DateTime(month.year, month.month, 1);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final leadingEmpty = firstDay.weekday - 1;
    final totalCells = leadingEmpty + daysInMonth;

    return Column(
      children: [
        Row(
          children: [
            IconButton(
              onPressed: onPrevMonth,
              icon: const Icon(Icons.chevron_left_rounded),
            ),
            Expanded(
              child: Text(
                '${_months[month.month - 1]} ${month.year}',
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
              ),
            ),
            IconButton(
              onPressed: onNextMonth,
              icon: const Icon(Icons.chevron_right_rounded),
            ),
          ],
        ),
        const SizedBox(height: 6),
        const Row(
          children: [
            Expanded(child: _WeekdayLabel('M')),
            Expanded(child: _WeekdayLabel('T')),
            Expanded(child: _WeekdayLabel('W')),
            Expanded(child: _WeekdayLabel('T')),
            Expanded(child: _WeekdayLabel('F')),
            Expanded(child: _WeekdayLabel('S')),
            Expanded(child: _WeekdayLabel('S')),
          ],
        ),
        const SizedBox(height: 6),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: totalCells,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: 4,
            crossAxisSpacing: 4,
          ),
          itemBuilder: (_, index) {
            if (index < leadingEmpty) {
              return const SizedBox.shrink();
            }
            final dayNum = index - leadingEmpty + 1;
            final day = DateTime(month.year, month.month, dayNum);
            final disabled = day.isBefore(today);
            final isStart = start != null && _sameDay(day, start!);
            final isEnd = end != null && _sameDay(day, end!);
            final inRange = start != null &&
                end != null &&
                day.isAfter(start!) &&
                day.isBefore(end!);

            return GestureDetector(
              onTap: disabled ? null : () => onDayTap(day),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                decoration: BoxDecoration(
                  color: isStart || isEnd
                      ? BorrowBoxUi.primary
                      : inRange
                          ? BorrowBoxUi.mint
                          : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: Text(
                    '$dayNum',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight:
                          isStart || isEnd ? FontWeight.w800 : FontWeight.w600,
                      color: disabled
                          ? Colors.grey.withValues(alpha: 0.45)
                          : (isStart || isEnd)
                              ? Colors.white
                              : inRange
                                  ? BorrowBoxUi.primary
                                  : null,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  // Checks whether two dates refer to the same calendar day.
  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

class _WeekdayLabel extends StatelessWidget {
  const _WeekdayLabel(this.text);
  final String text;
  @override
  // Builds a weekday label in the calendar header.
  Widget build(BuildContext context) => Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: BorrowBoxUi.muted,
        ),
      );
}

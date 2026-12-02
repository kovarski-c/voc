import 'package:material_ui/material_ui.dart';

import '../study_controller.dart';
import '../theme.dart';

const _dayShort = ['po', 'út', 'st', 'čt', 'pá', 'so', 'ne'];
const _months = [
  'Leden',
  'Únor',
  'Březen',
  'Duben',
  'Květen',
  'Červen',
  'Červenec',
  'Srpen',
  'Září',
  'Říjen',
  'Listopad',
  'Prosinec',
];

/// Karta série: řádek posledních 7 dní, po rozkliknutí kalendář po měsících.
/// Série je podbarvená souvislým proužkem, dny jsou ohníček (série) nebo
/// modrý plamínek (zmrazená série), pod ikonou je datum. V kalendáři se šipkami
/// listuje po měsících do historie.
class StreakCard extends StatefulWidget {
  final StudyController controller;
  const StreakCard({super.key, required this.controller});

  @override
  State<StreakCard> createState() => _StreakCardState();
}

class _StreakCardState extends State<StreakCard> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final today = c.today;
    final streak = c.streak;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      decoration: BoxDecoration(
        color: kSurface,
        borderRadius: BorderRadius.circular(22),
        boxShadow: softShadow(),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _open = !_open),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Row(
                    children: [
                      Icon(
                        Icons.local_fire_department_rounded,
                        size: 26,
                        color: streak > 0 ? kToneAmber.solidB : kFaint,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '$streak',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: streak > 0 ? kInk : kMuted,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'nejdelší série: ${c.bestStreak}',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: kMuted,
                          ),
                        ),
                      ),
                      AnimatedRotation(
                        turns: _open ? 0.5 : 0,
                        duration: const Duration(milliseconds: 200),
                        child: Icon(
                          Icons.expand_more_rounded,
                          size: 26,
                          color: kMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                _WeekRow(c: c, today: today),
              ],
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child:
                _open
                    ? Padding(
                      padding: const EdgeInsets.only(top: 14),
                      child: _Calendar(c: c, today: today),
                    )
                    : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}

/// Posledních 7 dní v jednom řádku (poslední = dnes).
class _WeekRow extends StatelessWidget {
  final StudyController c;
  final int today;
  const _WeekRow({required this.c, required this.today});

  @override
  Widget build(BuildContext context) {
    final days = [for (var i = 6; i >= 0; i--) today - i];
    return Row(
      children: [
        for (var i = 0; i < 7; i++)
          Expanded(
            child: _DayCell(
              top: _dayShort[StudyController.dateOf(days[i]).weekday - 1],
              date: '${StudyController.dateOf(days[i]).day}.',
              state: c.streakDayState(days[i]),
              joinLeft: i > 0 && c.streakDayState(days[i - 1]) != 0,
              joinRight: i < 6 && c.streakDayState(days[i + 1]) != 0,
              isToday: days[i] == today,
            ),
          ),
      ],
    );
  }
}

class _Calendar extends StatefulWidget {
  final StudyController c;
  final int today;
  const _Calendar({required this.c, required this.today});

  @override
  State<_Calendar> createState() => _CalendarState();
}

class _CalendarState extends State<_Calendar> {
  int _back = 0; // o kolik měsíců zpět od aktuálního

  static int _idx(DateTime d) => d.year * 12 + d.month - 1;

  @override
  Widget build(BuildContext context) {
    final c = widget.c;
    final now = StudyController.dateOf(widget.today);
    final oldest = _idx(StudyController.dateOf(c.firstStreakDay));
    final maxBack = (_idx(now) - oldest).clamp(0, 1 << 20);
    final idx = _idx(now) - _back;
    final month = DateTime.utc(idx ~/ 12, idx % 12 + 1);
    Widget arrow(IconData icon, String tip, VoidCallback? onTap) => Tooltip(
      message: tip,
      child: InkResponse(
        onTap: onTap,
        radius: 20,
        child: Padding(
          padding: const EdgeInsets.all(2),
          child: Icon(
            icon,
            size: 26,
            color: onTap == null ? kFaint.withValues(alpha: 0.5) : kMuted,
          ),
        ),
      ),
    );
    return Column(
      children: [
        Row(
          children: [
            arrow(
              Icons.chevron_left_rounded,
              'Předchozí měsíc',
              _back < maxBack ? () => setState(() => _back++) : null,
            ),
            Expanded(
              child: Text(
                '${_months[month.month - 1]} ${month.year}',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: kInk,
                ),
              ),
            ),
            arrow(
              Icons.chevron_right_rounded,
              'Následující měsíc',
              _back > 0 ? () => setState(() => _back--) : null,
            ),
          ],
        ),
        const SizedBox(height: 6),
        _Month(c: c, month: month, today: widget.today),
      ],
    );
  }
}

class _Month extends StatelessWidget {
  final StudyController c;
  final DateTime month;
  final int today;
  const _Month({required this.c, required this.month, required this.today});

  @override
  Widget build(BuildContext context) {
    final epoch = StudyController.dateOf(0);
    final lead = month.weekday - 1; // prázdné buňky před prvním
    final count = DateTime.utc(month.year, month.month + 1, 0).day;
    int dayOf(int dom) =>
        DateTime.utc(month.year, month.month, dom).difference(epoch).inDays;
    int stateAt(int dom) => dom < 1 || dom > count ? 0 : c.streakDayState(dayOf(dom));

    final rows = ((lead + count) / 7).ceil();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var r = 0; r < rows; r++)
          Row(
            children: [
              for (var col = 0; col < 7; col++)
                Expanded(child: _cell(r * 7 + col - lead + 1, col, count, stateAt, dayOf)),
            ],
          ),
      ],
    );
  }

  Widget _cell(
    int dom,
    int col,
    int count,
    int Function(int) stateAt,
    int Function(int) dayOf,
  ) {
    if (dom < 1 || dom > count) {
      return const SizedBox(height: 50);
    }
    final day = dayOf(dom);
    return _DayCell(
      date: '$dom.',
      state: stateAt(dom),
      joinLeft: col > 0 && stateAt(dom - 1) != 0,
      joinRight: col < 6 && stateAt(dom + 1) != 0,
      isToday: day == today,
      future: day > today,
    );
  }
}

/// Jedna buňka: [top] popisek (jen v týdenním řádku), ikona na proužku, datum.
class _DayCell extends StatelessWidget {
  final String? top;
  final String date;
  final int state; // 0 nic, 1 ohníček, 2 zmrazeno
  final bool joinLeft, joinRight, isToday, future;

  const _DayCell({
    this.top,
    required this.date,
    required this.state,
    required this.joinLeft,
    required this.joinRight,
    required this.isToday,
    this.future = false,
  });

  @override
  Widget build(BuildContext context) {
    final on = state != 0;
    final Widget icon;
    if (state == 1) {
      icon = Icon(
        Icons.local_fire_department_rounded,
        size: 24,
        color: kToneAmber.solidB,
      );
    } else if (state == 2) {
      icon = Icon(
        Icons.local_fire_department_rounded,
        size: 24,
        color: kToneBlue.solidA,
      );
    } else if (future) {
      icon = const SizedBox.shrink();
    } else {
      icon = Container(
        width: 7,
        height: 7,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isToday ? kFaint : kTrack,
        ),
      );
    }
    return Column(
      children: [
        if (top != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              top!,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
                color: isToday ? kInk : kMuted,
              ),
            ),
          ),
        // souvislý proužek: buňky na sebe těsně navazují
        Container(
          height: 32,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: on ? kToneAmber.solidB.withValues(alpha: 0.18) : null,
            borderRadius: BorderRadius.horizontal(
              left: Radius.circular(joinLeft ? 0 : 16),
              right: Radius.circular(joinRight ? 0 : 16),
            ),
          ),
          child: icon,
        ),
        const SizedBox(height: 2),
        Text(
          date,
          style: TextStyle(
            fontSize: 11,
            fontWeight: isToday ? FontWeight.w800 : FontWeight.w500,
            color: future ? kFaint : (isToday ? kInk : kMuted),
          ),
        ),
        const SizedBox(height: 4),
      ],
    );
  }
}

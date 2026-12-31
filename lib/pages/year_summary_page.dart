import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/course.dart';
import '../services/progress_store.dart';
import '../services/settings_store.dart';
import '../services/year_summary.dart';
import '../study_controller.dart';
import '../theme.dart';

/// Roční shrnutí: karty, mezi kterými se listuje prstem.
class YearSummaryPage extends StatefulWidget {
  final StudyController controller;
  final List<Course> courses;
  const YearSummaryPage({
    super.key,
    required this.controller,
    required this.courses,
  });

  @override
  State<YearSummaryPage> createState() => _YearSummaryPageState();
}

class _YearSummaryPageState extends State<YearSummaryPage> {
  static const _months = [
    'leden', 'únor', 'březen', 'duben', 'květen', 'červen',
    'červenec', 'srpen', 'září', 'říjen', 'listopad', 'prosinec',
  ];

  List<CourseYear>? _years;
  int? _bestMonth;
  int _page = 0;

  StudyController get c => widget.controller;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final stores = <ProgressStore>[];
    final years = <CourseYear>[];
    for (final course in widget.courses) {
      var store = c.store;
      if (course.id != c.course.id) {
        store = ProgressStore(course.id);
        await store.load(); // jen ke čtení, neukládá se
      }
      final y = YearSummary.forCourse(
        course,
        store,
        c.settings.forCourse(course.id),
      );
      if (y.activeDays == 0) continue;
      stores.add(store);
      years.add(y);
    }
    if (!mounted) return;
    setState(() {
      _years = years;
      _bestMonth = YearSummary.bestMonth(stores);
    });
  }

  Widget _text(String s, {double size = 17, bool bold = false}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Text(
      s,
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: size,
        fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
        color: kInk,
      ),
    ),
  );

  Widget _card(String title, List<Widget> children) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: kSurface,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          children: [
            _text(title, size: 24, bold: true),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    ),
  );

  /// Jedna karta s oddílem pro každý jazyk; jazyky bez obsahu se vynechají.
  Widget? _perCourse(String title, List<Widget> Function(CourseYear) body) {
    final children = <Widget>[];
    for (final y in _years!) {
      final b = body(y);
      if (b.isEmpty) continue;
      children
        ..add(const SizedBox(height: 12))
        ..add(_text(y.course.backLabel, bold: true))
        ..addAll(b);
    }
    return children.isEmpty ? null : _card(title, children);
  }

  String _num(double v) => v.toStringAsFixed(1).replaceAll('.', ',');

  void _setNewWords(Course course, int v) {
    if (course.id == c.course.id) {
      c.setNewWordsGoal(v);
    } else {
      c.settings.forCourse(course.id).newWordsGoal = v;
      SettingsStore.save(c.settings);
    }
    setState(() {});
  }

  Widget _chips(List<int> values, int selected, ValueChanged<int> onTap) => Wrap(
    spacing: 8,
    alignment: WrapAlignment.center,
    children: [
      for (final v in values)
        ChoiceChip(
          label: Text('$v'),
          selected: v == selected,
          onSelected: (on) => onTap(on ? v : 0),
        ),
    ],
  );

  List<Widget> _pages() {
    final month = _bestMonth;
    return [
      _card('Tvůj rok ${YearSummary.year()}', [
        _text('Aktivních dní: ${YearSummary.activeDays(c.streakStore)}'),
        _text(
          'Nejdelší série: ${YearSummary.longestStreak(c.streakStore)} dní',
        ),
        if (month != null) _text('Nejpilnější měsíc: ${_months[month - 1]}'),
      ]),
      _perCourse(
        'Slovíčka',
        (y) => [
          _text('Nově naučená: ${y.learned}', size: 22, bold: true),
          _text('Opakování: ${y.reviewed}'),
          if (y.growth.length > 1)
            SizedBox(
              height: 80,
              width: double.infinity,
              child: CustomPaint(painter: _Growth(y.growth, kBlue)),
            ),
        ],
      ),
      _perCourse(
        'Tempo',
        (y) => [
          _text('${_num(y.perDay)} nových slov denně'),
          _text('${_num(y.perActiveDay)} za aktivní den'),
        ],
      ),
      _perCourse(
        'Nejzáludnější slova',
        (y) => [
          for (final w in y.hardest)
            _text('${w.word} (${w.meaning}), zapomenuto ${w.lapses}×'),
        ],
      ),
      _perCourse(
        'Úspěchy',
        (y) => [
          if (y.levels.isNotEmpty) _text('Úrovně: ${y.levels.join(', ')}'),
          if (y.badges.isNotEmpty)
            _text('Štíty za slova: ${y.badges.join(', ')}'),
        ],
      ),
      _perCourse(
        'Výhled',
        (y) => [
          if (y.daysToNext != null)
            _text(
              'Tímto tempem budeš na ${y.next!.code} za '
              '${y.daysToNext} ${y.daysToNext == 1 ? 'den' : y.daysToNext! < 5 ? 'dny' : 'dní'}.',
            ),
        ],
      ),
      _card('Předsevzetí', [
        _text('Dobrovolné. Jen změní nastavení.', size: 14),
        for (final y in _years!) ...[
          _text('${y.course.backLabel}: nových slov denně', bold: true),
          _chips(
            const [5, 10, 15],
            c.settings.forCourse(y.course.id).newWordsGoal,
            (v) {
              if (v > 0) _setNewWords(y.course, v);
            },
          ),
        ],
        const SizedBox(height: 12),
        _text('Cílová série (dní)', bold: true),
        _chips(const [30, 100, 365], c.settings.streakTarget, (v) {
          c.settings.streakTarget = v;
          SettingsStore.save(c.settings);
          setState(() {});
        }),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Hotovo'),
        ),
      ]),
    ].whereType<Widget>().toList();
  }

  @override
  Widget build(BuildContext context) {
    final pages = _years == null ? null : _pages();
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(backgroundColor: kBg, foregroundColor: kInk),
      body:
          pages == null
              ? const Center(child: CircularProgressIndicator())
              : SafeArea(
                child: Column(
                  children: [
                    Expanded(
                      child: PageView(
                        onPageChanged: (i) => setState(() => _page = i),
                        children: pages,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        '${_page + 1} / ${pages.length}',
                        style: TextStyle(color: kMuted),
                      ),
                    ),
                  ],
                ),
              ),
    );
  }
}

/// Jednoduchá čára růstu slovní zásoby.
class _Growth extends CustomPainter {
  final List<int> values;
  final Color color;
  const _Growth(this.values, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final lo = values.reduce(math.min);
    final span = math.max(1, values.reduce(math.max) - lo);
    final path = Path();
    for (var i = 0; i < values.length; i++) {
      final x = size.width * i / (values.length - 1);
      final y = size.height - 4 - (size.height - 8) * (values[i] - lo) / span;
      i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
  }

  @override
  bool shouldRepaint(_Growth old) => old.values != values || old.color != color;
}

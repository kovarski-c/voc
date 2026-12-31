import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/day_stat.dart';
import '../theme.dart';

/// Rozsahy grafu: počet dní (null = odvždy).
const _ranges = <(String, int?)>[
  ('Týden', 7),
  ('Měsíc', 30),
  ('Rok', 365),
  ('Vše', null),
];

String _date(DateTime d) => '${d.day}. ${d.month}. ${d.year}';
String _short(DateTime d) => '${d.day}. ${d.month}.';

/// Graf růstu slovní zásoby jako u investic: čára s plochou, dole volba
/// týden / měsíc / rok / odvždy. Dotykem nebo tažením se vybírá den.
class VocabChart extends StatefulWidget {
  /// Body za posledních `span` dní (null = odvždy), viz
  /// `StudyController.vocabSeries`.
  final List<VocabPoint> Function(int? span) series;

  /// Slova mimo graf (výchozí stav) a celkový počet slov: když je [baseline]
  /// kladná, ukáže se pod číslem poznámka.
  final int baseline;
  final int total;

  const VocabChart({
    super.key,
    required this.series,
    this.baseline = 0,
    this.total = 0,
  });

  @override
  State<VocabChart> createState() => _VocabChartState();
}

class _VocabChartState extends State<VocabChart> {
  int _range = 1; // výchozí měsíc
  int? _sel;

  static const double _h = 170;
  static const double _gutter = 38;

  @override
  Widget build(BuildContext context) {
    final pts = widget.series(_ranges[_range].$2);
    final sel = (_sel != null && _sel! < pts.length) ? _sel : null;
    final shown = pts.isEmpty ? null : pts[sel ?? pts.length - 1];
    final delta = pts.length < 2 ? 0 : pts.last.words - pts.first.words;
    final accent = kToneBlue.accent;

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
      decoration: BoxDecoration(
        color: kSurface,
        borderRadius: BorderRadius.circular(22),
        boxShadow: softShadow(),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Slovní zásoba',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: kMuted,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            shown == null ? '0 slov' : '${shown.words} ${_words(shown.words)}',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: kInk,
            ),
          ),
          Text(
            sel != null
                ? _date(shown!.date)
                : (delta == 0
                    ? 'v tomto období beze změny'
                    : '${delta > 0 ? '+' : ''}$delta za ${_ranges[_range].$1.toLowerCase() == 'vše' ? 'celou dobu' : _per(_range)}'),
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: sel != null || delta <= 0 ? kMuted : accent,
            ),
          ),
          if (widget.baseline > 0)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                'Celkem ${widget.total} ${_words(widget.total)}, v grafu jsou '
                'bez ${widget.baseline} (Umím, test nebo z doby před sledováním).',
                style: TextStyle(fontSize: 11.5, color: kMuted, height: 1.3),
              ),
            ),
          const SizedBox(height: 14),
          if (pts.length < 2)
            SizedBox(
              height: _h,
              child: Center(
                child: Text(
                  'Zatím je málo dat na graf.',
                  style: TextStyle(fontSize: 13, color: kMuted),
                ),
              ),
            )
          else
            LayoutBuilder(
              builder: (context, box) {
                final plotW = box.maxWidth - _gutter;
                void pick(double dx) {
                  final i = (dx / plotW * (pts.length - 1))
                      .round()
                      .clamp(0, pts.length - 1);
                  if (i != _sel) setState(() => _sel = i);
                }

                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (d) => pick(d.localPosition.dx),
                  onHorizontalDragStart: (d) => pick(d.localPosition.dx),
                  onHorizontalDragUpdate: (d) => pick(d.localPosition.dx),
                  child: SizedBox(
                    height: _h + 22,
                    width: double.infinity,
                    child: CustomPaint(
                      painter: _VocabPainter(
                        values: [for (final p in pts) p.words],
                        first: _short(pts.first.date),
                        mid: _short(pts[pts.length ~/ 2].date),
                        last: _short(pts.last.date),
                        sel: sel,
                        line: kToneBlue.solidA,
                        grid: kTrack,
                        text: kMuted,
                        surface: kSurface,
                        gutter: _gutter,
                        plotHeight: _h,
                      ),
                    ),
                  ),
                );
              },
            ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (var i = 0; i < _ranges.length; i++)
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap:
                        () => setState(() {
                          _range = i;
                          _sel = null;
                        }),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      height: 34,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color:
                            i == _range
                                ? kToneBlue.solidA.withValues(alpha: 0.14)
                                : null,
                        borderRadius: BorderRadius.circular(17),
                      ),
                      child: Text(
                        _ranges[i].$1,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight:
                              i == _range ? FontWeight.w800 : FontWeight.w600,
                          color: i == _range ? kToneBlue.accent : kMuted,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  static String _words(int n) =>
      n == 1 ? 'slovo' : (n >= 2 && n <= 4 ? 'slova' : 'slov');

  static String _per(int i) => switch (i) {
    0 => 'týden',
    1 => 'měsíc',
    _ => 'rok',
  };
}

class _VocabPainter extends CustomPainter {
  final List<int> values;
  final String first, mid, last;
  final int? sel;
  final Color line, grid, text, surface;
  final double gutter, plotHeight;

  _VocabPainter({
    required this.values,
    required this.first,
    required this.mid,
    required this.last,
    required this.sel,
    required this.line,
    required this.grid,
    required this.text,
    required this.surface,
    required this.gutter,
    required this.plotHeight,
  });

  void _label(Canvas c, String s, Offset o, {TextAlign align = TextAlign.left}) {
    final tp = TextPainter(
      text: TextSpan(text: s, style: TextStyle(fontSize: 11, color: text)),
      textDirection: TextDirection.ltr,
    )..layout();
    final dx = switch (align) {
      TextAlign.center => o.dx - tp.width / 2,
      TextAlign.right => o.dx - tp.width,
      _ => o.dx,
    };
    tp.paint(c, Offset(dx, o.dy - tp.height / 2));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final plotW = size.width - gutter;
    final mn = values.reduce(math.min), mx = values.reduce(math.max);
    final pad = math.max(1.0, (mx - mn) * 0.12);
    final lo = math.max(0.0, mn - pad), hi = mx + pad;
    double x(int i) => i / (values.length - 1) * plotW;
    double y(num v) => plotHeight - (v - lo) / (hi - lo) * plotHeight;

    // vodorovné čáry a popisky vpravo
    for (var g = 0; g < 4; g++) {
      final v = lo + (hi - lo) * g / 3;
      final gy = y(v);
      canvas.drawLine(
        Offset(0, gy),
        Offset(plotW, gy),
        Paint()
          ..color = grid
          ..strokeWidth = 1,
      );
      _label(canvas, '${v.round()}', Offset(plotW + 6, gy));
    }

    final path = Path()..moveTo(x(0), y(values[0]));
    for (var i = 1; i < values.length; i++) {
      path.lineTo(x(i), y(values[i]));
    }
    final area =
        Path.from(path)
          ..lineTo(x(values.length - 1), plotHeight)
          ..lineTo(0, plotHeight)
          ..close();
    canvas.drawPath(
      area,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [line.withValues(alpha: 0.28), line.withValues(alpha: 0.0)],
        ).createShader(Rect.fromLTWH(0, 0, plotW, plotHeight)),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round
        ..color = line,
    );

    // popisky osy x
    _label(canvas, first, Offset(0, plotHeight + 14));
    _label(canvas, mid, Offset(plotW / 2, plotHeight + 14), align: TextAlign.center);
    _label(canvas, last, Offset(plotW, plotHeight + 14), align: TextAlign.right);

    final i = sel ?? values.length - 1;
    final p = Offset(x(i), y(values[i]));
    if (sel != null) {
      canvas.drawLine(
        Offset(p.dx, 0),
        Offset(p.dx, plotHeight),
        Paint()
          ..color = line.withValues(alpha: 0.5)
          ..strokeWidth = 1.2,
      );
    }
    canvas.drawCircle(p, 5.5, Paint()..color = surface);
    canvas.drawCircle(p, 4, Paint()..color = line);
  }

  @override
  bool shouldRepaint(_VocabPainter o) =>
      o.values != values || o.sel != sel || o.line != line || o.text != text;
}

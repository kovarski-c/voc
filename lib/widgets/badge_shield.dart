import 'package:flutter/services.dart' show rootBundle;
import 'package:jovial_svg/jovial_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../models/level.dart';
import '../theme.dart';

/// Tvar odznaku podle vzácnosti. Každý další stupeň k předchozímu něco přidá.
enum BadgeShape { plain, rimmed, star, crown }

/// Jediné místo, kde se rozhoduje o tvaru odznaku za [milestone] slov.
BadgeShape shapeFor(int milestone) {
  if (milestone > 3000) return BadgeShape.crown;
  if (milestone >= 1500) return BadgeShape.star;
  if (milestone >= 200) return BadgeShape.rimmed;
  return BadgeShape.plain;
}

/// Barva odznaku: bod na souvislé škále amber → žlutá → zelená → modrá →
/// fialová (stejné odstíny jako štíty A1 až C1). Zobrazené odznaky [visible]
/// jsou po škále rozložené rovnoměrně podle pořadí, takže první je amber,
/// poslední fialový a čím víc odznaků, tím jsou si sousední podobnější.
/// Když se seznam zkrátí, barvy se přepočítají.
({Color light, Color dark}) badgeColors(int milestone, List<int> visible) {
  final stops = [levelA1(0), levelA2(0), levelB1(0), levelB2(0), levelC1(0)];
  final n = visible.length;
  final i = visible.indexOf(milestone);
  final t = (n <= 1 || i < 0 ? 0.0 : i / (n - 1)) * (stops.length - 1);
  final a = t.floor().clamp(0, stops.length - 2);
  final f = t - a;
  return (
    light: Color.lerp(stops[a].light, stops[a + 1].light, f)!,
    dark: Color.lerp(stops[a].dark, stops[a + 1].dark, f)!,
  );
}

/// Levé půlky štítů (100x256), pravá se dělá překlopením. Pořadí odpovídá
/// [BadgeShape]: badge1 prostý, badge2 okraj, badge3 hvězda, badge4 korunka.
const _assets = [
  'assets/images/badge1.svg',
  'assets/images/badge2.svg',
  'assets/images/badge3.svg',
  'assets/images/badge4.svg',
];
final _sources = [
  for (final a in _assets) ScalableImageSource.fromSvg(rootBundle, a),
];

/// Druhá půlka: ve světlém režimu tmavší, v tmavém světlejší.
Color _otherHalf(Color c) {
  final hsl = HSLColor.fromColor(c);
  final d = palette.dark ? 0.08 : -0.08;
  return hsl.withLightness((hsl.lightness + d).clamp(0.0, 1.0)).toColor();
}

/// Odznak za počet naučených slov. Nezískaný = obě půlky jednou šedou.
/// Číslo se v odznaku nekreslí.
class BadgeShield extends StatelessWidget {
  final int milestone;
  final bool earned;
  final double width;

  /// Všechny právě zobrazené odznaky (určují barvu), viz
  /// `StudyController.visibleBadges`.
  final List<int> visible;

  const BadgeShield({
    super.key,
    required this.milestone,
    required this.visible,
    required this.earned,
    this.width = 48,
  });

  // půlka je 100x256, celý štít tedy 200x256
  double get height => width * 1.28;

  Widget _half(int shape, Color color) => ColorFiltered(
    colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
    child: ScalableImageWidget.fromSISource(
      si: _sources[shape],
      fit: BoxFit.fill,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final shape = shapeFor(milestone).index;
    final Color left, right;
    if (earned) {
      left = badgeColors(milestone, visible).dark;
      right = _otherHalf(left);
    } else {
      left = right = kInactShieldBg;
    }
    final half = width / 2;
    const overlap = 0.5; // zakryje tenkou spáru mezi půlkami
    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: 0,
            width: half,
            height: height,
            child: _half(shape, left),
          ),
          Positioned(
            left: half - overlap,
            top: 0,
            width: half + overlap,
            height: height,
            child: Transform(
              alignment: Alignment.center,
              transform: Matrix4.diagonal3Values(-1, 1, 1),
              child: _half(shape, right),
            ),
          ),
        ],
      ),
    );
  }
}

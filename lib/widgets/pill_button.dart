import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Velké zaoblené tlačítko: vyplněné (s jemným přechodem), jen s obrysem, nebo
/// v měkkém tónu jako ToneButton (když je zadané [tone]).
class PillButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool filled;
  final Color? colorOverride; // null = hlavní barva tématu
  Color get color => colorOverride ?? kBlue;
  final double height;
  final double fontSize;

  /// Když je zadaný, tlačítko má měkký přechod tónu a okraj jako ToneButton
  /// (text v barvě accent, ikona solidA, bez záře); [color] se pak nepoužije.
  final Tone? tone;

  const PillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.filled = true,
    Color? color,
    this.height = 56,
    this.fontSize = 17,
    this.tone,
  }) : colorOverride = color;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(height / 2);
    final t = tone;
    final fg = t != null ? t.accent : (filled ? Colors.white : color);
    final iconColor = t != null ? t.solidA : fg;
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
        ),
        if (icon != null) ...[
          const SizedBox(width: 8),
          Icon(icon, size: fontSize + 5, color: iconColor),
        ],
      ],
    );

    return Opacity(
      opacity: onPressed == null ? 0.45 : 1,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          borderRadius: radius,
          gradient:
              t != null
                  ? t.soft()
                  : (filled
                      ? LinearGradient(
                        colors: [Color.lerp(color, Colors.white, 0.22)!, color],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                      : null),
          color: (t != null || filled) ? null : kSurface,
          border:
              t != null
                  ? Border.all(
                    color: kSurface.withValues(alpha: 0.9),
                    width: palette.dark ? 0 : 1.5,
                  )
                  : (filled ? null : Border.all(color: color, width: 2)),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: radius,
            onTap: onPressed,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Center(child: content),
            ),
          ),
        ),
      ),
    );
  }
}

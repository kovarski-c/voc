import 'package:material_ui/material_ui.dart';

/// Barevná schémata (volí se v nastavení). Světlý/tmavý režim je nezávislý
/// (viz [AppBrightness]); každé schéma má světlou i tmavou paletu.
///
/// Nové schéma přidáš ve 3 krocích:
///  1) přidej hodnotu na KONEC výčtu (pořadí se ukládá do nastavení),
///  2) vytvoř dvě konstanty AppPalette (světlou a tmavou),
///  3) přidej řádek do mapy [_schemes] níže.
enum AppThemeId {
  classic('Klasické'),
  autumn('Podzimní'),
  winter('Zimní'),
  material('Podle tapety'),
  christmas('Vánoční');

  final String label;
  const AppThemeId(this.label);
}

/// Světlý / tmavý režim (volí se v nastavení nezávisle na schématu).
enum AppBrightness {
  system('Podle systému'),
  light('Světlý'),
  dark('Tmavý');

  final String label;
  const AppBrightness(this.label);
}

/// Měkký stín pro bílé karty.
List<BoxShadow> softShadow([double opacity = 0.07]) => [
  BoxShadow(
    color: Colors.black.withValues(alpha: opacity),
    blurRadius: 18,
    offset: const Offset(0, 6),
  ),
];

/// Barevný tón: měkký přechod výplně + sytá barva + barvy textu na výplni.
/// Význam: zelená = opakování, žlutá = učení, modrá/fialová = hlavní akce a nové.
class Tone {
  final Color a; // měkký přechod: levý horní roh
  final Color b; // měkký přechod: pravý dolní roh
  final Color accent; // sytá barva (čísla, ikony)
  final Color solidA; // sytý přechod (kruh, dlaždice)
  final Color solidB;
  final Color ink; // nadpis na výplni
  final Color inkSoft; // podtitulek na výplni
  final Color onSolid; // ikona na sytém kruhu

  const Tone({
    required this.a,
    required this.b,
    required this.accent,
    required this.solidA,
    required this.solidB,
    required this.ink,
    required this.inkSoft,
    required this.onSolid,
  });

  /// Odvodí tón z jedné barvy (pro barvy mimo paletu, např. úrovně).
  /// Výplň je barva smíchaná s povrchem; text se přibližuje k černé
  /// (světlé téma) nebo k bílé (tmavé téma), aby měl vždy kontrast.
  factory Tone.fromColor(Color c, {bool? isDark, Color? surface}) {
    final darkMode = isDark ?? palette.dark;
    final surf = surface ?? kSurface;
    final toward = darkMode ? Colors.white : Colors.black;
    return Tone(
      a: Color.lerp(c, surf, 0.85)!,
      b: Color.lerp(c, surf, 0.70)!,
      accent: c,
      solidA: c,
      solidB: c,
      ink: Color.lerp(c, toward, 0.45)!,
      inkSoft: Color.lerp(c, toward, 0.25)!,
      onSolid: Colors.white,
    );
  }

  /// Měkký přechod výplně; [alpha] < 1 ho zesvětlí (pro menší prvky).
  LinearGradient soft([double alpha = 1]) => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [a.withValues(alpha: alpha), b.withValues(alpha: alpha)],
  );

  /// Sytý přechod (kruh s ikonou).
  LinearGradient get solid => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [solidA, solidB],
  );
}

/// Celá barevná paleta jednoho tématu.
class AppPalette {
  final bool dark; // tmavá paleta
  final Color bg; // pozadí obrazovek
  final Color
  surface; // karty, dialogy, spodní lišta (ve světlých paletách bílá)
  final Color blue; // hlavní barva (přepínače, posuvníky, akce)
  final Color ink; // hlavní text
  final Color muted; // doplňkový text
  final Color track; // neutrální pruhy, podklad přepínačů, okraje
  final Color faint; // vypnuté ikony, jemné čáry
  final Color offBg; // pozadí vypnutého tlačítka
  final Color offBorder; // okraj vypnuté karty
  final Color inactShieldBg;
  final Color inactShieldTxt;
  final Color actShieldTxt;
  final Tone toneBlue; // hlavní akce, nová slova
  final Tone toneGreen; // opakování
  final Tone toneAmber; // učení
  final Tone toneNeutral;
  final Color purpleA;
  final Color purpleB;

  const AppPalette({
    this.dark = false,
    required this.bg,
    this.surface = const Color(0xFFFFFFFF),
    required this.blue,
    required this.ink,
    required this.muted,
    required this.track,
    required this.faint,
    required this.offBg,
    required this.offBorder,
    required this.inactShieldBg,
    required this.inactShieldTxt,
    required this.actShieldTxt,
    required this.toneBlue,
    required this.toneGreen,
    required this.toneAmber,
    required this.toneNeutral,
    required this.purpleA,
    required this.purpleB,
  });
}

const AppPalette kClassicLightPalette = AppPalette(
  bg: Color(0xFFF4F6FA),
  blue: Color(0xFF2F6FED),
  ink: Color(0xFF1D1B20),
  muted: Color(0xFF767676),
  track: Color(0xFFE6EAF2),
  faint: Color(0xFFB4BBC7),
  offBg: Color(0xFFEDEFF4),
  inactShieldBg: Color.fromRGBO(238, 238, 238, 1),
  inactShieldTxt: Color(0xFF767676),
  actShieldTxt: Color(0xFFFFFFFF),
  offBorder: Color(0xFFD9DDE6),
  purpleA: Color.fromARGB(255, 106, 77, 235),
  purpleB: Color(0xFF3B4A99),
  toneBlue: Tone(
    a: Color(0xFFC4D8FF),
    b: Color.fromARGB(255, 230, 231, 251),
    accent: Color(0xFF2F6FED),
    solidA: Color(0xFF2F6FED),
    solidB: Color.fromARGB(255, 106, 77, 235),
    ink: Color(0xFF1F2A6B),
    inkSoft: Color(0xFF3B4A99),
    onSolid: Color(0xFFE6EDFF),
  ),
  toneGreen: Tone(
    a: Color(0xFFBDEBD2),
    b: Color.fromARGB(255, 218, 244, 218),
    accent: Color(0xFF168A5B),
    solidA: Color(0xFF23C16B),
    solidB: Color(0xFF14A3A8),
    ink: Color(0xFF11513A),
    inkSoft: Color(0xFF1D6E52),
    onSolid: Color(0xFFE3F8EE),
  ),
  toneAmber: Tone(
    a: Color(0xFFFFE1A0),
    b: Color.fromARGB(255, 251, 241, 210),
    accent: Color.fromARGB(255, 217, 140, 16),
    solidA: Color(0xFFFFB300),
    solidB: Color(0xFFFF7A45),
    ink: Color(0xFF6B3E08),
    inkSoft: Color(0xFF8F5410),
    onSolid: Color(0xFFFFF3DC),
  ),
  toneNeutral: Tone(
    a: Color(0xFFD6DCE8),
    b: Color(0xFFE6EBF3),
    accent: Color(0xFF535D6E),
    solidA: Color(0xFF737E92),
    solidB: Color(0xFF555F72),
    ink: Color(0xFF343B47),
    inkSoft: Color(0xFF586274),
    onSolid: Color(0xFFF8FAFC),
  ),
);

/// Podzim: krémové pozadí, cihlová (hlavní), olivová (opakování), hořčicová (učení).
const AppPalette kAutumnLightPalette = AppPalette(
  bg: Color(0xFFFFF7EF),
  blue: Color(0xFFC4572D),
  ink: Color(0xFF3B2A20),
  muted: Color(0xFF7F6E62),
  track: Color(0xFFEFE3D3),
  faint: Color(0xFFC9B9A8),
  offBg: Color(0xFFF3EADF),
  offBorder: Color(0xFFE4D6C5),
  inactShieldBg: Color(0xFFF3EADF),
  inactShieldTxt: Color(0xFF7F6E62),
  actShieldTxt: Color(0xFFFFFFFF),
  purpleA: Color(0xFF8C467A),
  purpleB: Color(0xFF633257),
  toneBlue: Tone(
    a: Color(0xFFF6D2BE),
    b: Color(0xFFFBE6DA),
    accent: Color(0xFFB5472A),
    solidA: Color(0xFFC4572D),
    solidB: Color(0xFF9E3B2B),
    ink: Color(0xFF5A2412),
    inkSoft: Color(0xFF8A3B22),
    onSolid: Color(0xFFFFE9DD),
  ),
  toneGreen: Tone(
    a: Color(0xFFD4DEA8),
    b: Color(0xFFE5ECC7),
    accent: Color(0xFF536625),
    solidA: Color(0xFF758F35),
    solidB: Color(0xFF52661F),
    ink: Color(0xFF24300D),
    inkSoft: Color(0xFF4A5B1D),
    onSolid: Color(0xFFF4F8EA),
  ),
  toneAmber: Tone(
    a: Color(0xFFF7D19E),
    b: Color(0xFFF0E0CB),
    accent: Color(0xFF8C4C0C),
    solidA: Color(0xFFE89E0A),
    solidB: Color(0xFFC77800),
    ink: Color(0xFF422705),
    inkSoft: Color(0xFF704313),
    onSolid: Color(0xFFFFF9EE),
  ),
  toneNeutral: Tone(
    a: Color(0xFFE5D7C7),
    b: Color(0xFFF0E5D8),
    accent: Color(0xFF6D5B4C),
    solidA: Color(0xFF8C7765),
    solidB: Color(0xFF6E5B4B),
    ink: Color(0xFF47382C),
    inkSoft: Color(0xFF6E5B4C),
    onSolid: Color(0xFFFFF9F2),
  ),
);

/// Zima (light): purpurová a světle modrá na jemném zimním podkladu.
const AppPalette kWinterLightPalette = AppPalette(
  bg: Color(0xFFF7F5FA),
  blue: Color(0xFF7A3E8A),
  ink: Color(0xFF241A2E),
  muted: Color(0xFF6B5F78),
  track: Color(0xFFE9E4F0),
  faint: Color(0xFFC2B8CE),
  offBg: Color(0xFFEEEAF5),
  offBorder: Color(0xFFD8D0E6),
  inactShieldBg: Color(0xFFEEEAF5),
  inactShieldTxt: Color(0xFF6B5F78),
  actShieldTxt: Color(0xFFFFFFFF),
  purpleA: Color(0xFF8E449E),
  purpleB: Color(0xFF5E296B),
  toneBlue: Tone(
    a: Color(0xFFE3D4F2),
    b: Color(0xFFF1E9FA),
    accent: Color(0xFF6B3480),
    solidA: Color(0xFF8749A1),
    solidB: Color(0xFF642E7A),
    ink: Color(0xFF341442),
    inkSoft: Color(0xFF552469),
    onSolid: Color(0xFFFAF5FF),
  ),
  toneGreen: Tone(
    a: Color(0xFFD2E6E0),
    b: Color(0xFFE8F4F0),
    accent: Color(0xFF236B5C),
    solidA: Color(0xFF348776),
    solidB: Color(0xFF206355),
    ink: Color(0xFF103830),
    inkSoft: Color(0xFF1D574B),
    onSolid: Color(0xFFF0FAF7),
  ),
  toneAmber: Tone(
    a: Color(0xFFD2E8FC),
    b: Color(0xFFEAF4FE),
    accent: Color(0xFF2569A8),
    solidA: Color(0xFF4B94D6),
    solidB: Color(0xFF2A70B0),
    ink: Color(0xFF123659),
    inkSoft: Color(0xFF215382),
    onSolid: Color(0xFFF2F8FF),
  ),
  toneNeutral: Tone(
    a: Color(0xFFE4E0EC),
    b: Color(0xFFF2EFF7),
    accent: Color(0xFF5E576E),
    solidA: Color(0xFF7D758F),
    solidB: Color(0xFF5E5670),
    ink: Color(0xFF322D3E),
    inkSoft: Color(0xFF534C66),
    onSolid: Color(0xFFFAF9FC),
  ),
);

/// Vánoční (light): hřejivý krémový podklad, teplá fialová #430541 (hlavní), teplá jedlová (opakování), pomeranč (učení).
const AppPalette kChristmasLightPalette = AppPalette(
  bg: Color(0xFFFAF5F3),
  blue: Color(0xFF430541),
  ink: Color(0xFF240B1F),
  muted: Color(0xFF735A68),
  track: Color(0xFFEDE2DE),
  faint: Color(0xFFC9B6B5),
  offBg: Color(0xFFF3E9E6),
  offBorder: Color(0xFFE0CFCB),
  inactShieldBg: Color(0xFFF3E9E6),
  inactShieldTxt: Color(0xFF735A68),
  actShieldTxt: Color(0xFFFFFFFF),
  purpleA: Color(0xFF6E1665),
  purpleB: Color(0xFF430541),
  toneBlue: Tone(
    a: Color(0xFFEED5E8),
    b: Color(0xFFF7E9F2),
    accent: Color(0xFF430541),
    solidA: Color(0xFF6E1665),
    solidB: Color(0xFF430541),
    ink: Color(0xFF2E0429),
    inkSoft: Color(0xFF591450),
    onSolid: Color(0xFFFFF5FC),
  ),
  toneGreen: Tone(
    a: Color(0xFFD8E6CC),
    b: Color(0xFFEBF2E1),
    accent: Color(0xFF2F6327),
    solidA: Color(0xFF427D36),
    solidB: Color(0xFF27541F),
    ink: Color(0xFF173612),
    inkSoft: Color(0xFF2B5922),
    onSolid: Color(0xFFF3FAF0),
  ),
  toneAmber: Tone(
    a: Color(0xFFFCE0BA),
    b: Color(0xFFFEF0D8),
    accent: Color(0xFFD66415),
    solidA: Color(0xFFF28222),
    solidB: Color(0xFFCC5C0E),
    ink: Color(0xFF4F2003),
    inkSoft: Color(0xFF803708),
    onSolid: Color(0xFFFFF8EE),
  ),
  toneNeutral: Tone(
    a: Color(0xFFE8DDD9),
    b: Color(0xFFF4ECE9),
    accent: Color(0xFF665359),
    solidA: Color(0xFF857077),
    solidB: Color(0xFF665359),
    ink: Color(0xFF382A2F),
    inkSoft: Color(0xFF5C4A50),
    onSolid: Color(0xFFFAF7F6),
  ),
);

/// Klasické schéma, tmavý režim: téměř černé pozadí, tmavě šedé karty.
const AppPalette kClassicDarkPalette = AppPalette(
  dark: true,
  bg: Color(0xFF0F1115),
  surface: Color(0xFF1A1D24),
  blue: Color(0xFF6C9BFF),
  ink: Color(0xFFECEEF3),
  muted: Color(0xFF9AA0AC),
  track: Color(0xFF2A2F3A),
  faint: Color(0xFF5A6170),
  offBg: Color(0xFF22262F),
  offBorder: Color(0xFF30353F),
  inactShieldBg: Color(0xFF30353F),
  inactShieldTxt: Color(0xFF9AA0AC),
  actShieldTxt: Color(0xFFFFFFFF),
  purpleA: Color(0xFF8A72F0),
  purpleB: Color(0xFF4A5BB8),
  toneBlue: Tone(
    a: Color(0xFF22345E),
    b: Color(0xFF2A2750),
    accent: Color(0xFF8DB1FF),
    solidA: Color(0xFF3F7BFF),
    solidB: Color(0xFF7A5CF0),
    ink: Color(0xFFDCE6FF),
    inkSoft: Color(0xFFA9BAF0),
    onSolid: Color(0xFFF0F4FF),
  ),
  toneGreen: Tone(
    a: Color(0xFF1C4033),
    b: Color(0xFF1F3A2A),
    accent: Color(0xFF4FD39A),
    solidA: Color(0xFF23C16B),
    solidB: Color(0xFF14A3A8),
    ink: Color(0xFFD6F5E6),
    inkSoft: Color(0xFF9ADBBD),
    onSolid: Color(0xFFE9FBF2),
  ),
  toneAmber: Tone(
    a: Color(0xFF4A3716),
    b: Color(0xFF3D2F1A),
    accent: Color(0xFFFFB84D),
    solidA: Color(0xFFFFB300),
    solidB: Color(0xFFFF7A45),
    ink: Color(0xFFFFE8BF),
    inkSoft: Color(0xFFE6BE7E),
    onSolid: Color(0xFFFFF3DC),
  ),
  toneNeutral: Tone(
    a: Color(0xFF2A2F3A),
    b: Color(0xFF222731),
    accent: Color(0xFFAEB6C4),
    solidA: Color(0xFF6B7485),
    solidB: Color(0xFF4E5666),
    ink: Color(0xFFD6DCE6),
    inkSoft: Color(0xFF9EA7B7),
    onSolid: Color(0xFFF3F6FA),
  ),
);

/// Podzim, tmavý režim: teplé hnědé pozadí, cihlová, olivová a hořčicová.
const AppPalette kAutumnDarkPalette = AppPalette(
  dark: true,
  bg: Color(0xFF17120E),
  surface: Color(0xFF241C16),
  blue: Color(0xFFE57A4E),
  ink: Color(0xFFF3E7DB),
  muted: Color(0xFFA8978A),
  track: Color(0xFF352B22),
  faint: Color(0xFF6B5A4C),
  offBg: Color(0xFF2B221A),
  offBorder: Color(0xFF3A2F25),
  inactShieldBg: Color(0xFF352B22),
  inactShieldTxt: Color(0xFFA8978A),
  actShieldTxt: Color(0xFFFFFFFF),
  purpleA: Color(0xFFB05A9A),
  purpleB: Color(0xFF7A3F6C),
  toneBlue: Tone(
    a: Color(0xFF4A2619),
    b: Color(0xFF3B2218),
    accent: Color(0xFFFF9A72),
    solidA: Color(0xFFC4572D),
    solidB: Color(0xFF9E3B2B),
    ink: Color(0xFFFFE0D2),
    inkSoft: Color(0xFFE0A58C),
    onSolid: Color(0xFFFFE9DD),
  ),
  toneGreen: Tone(
    a: Color(0xFF2E3A16),
    b: Color(0xFF28331A),
    accent: Color(0xFFA9C65A),
    solidA: Color(0xFF758F35),
    solidB: Color(0xFF52661F),
    ink: Color(0xFFE6EFC8),
    inkSoft: Color(0xFFBFD08A),
    onSolid: Color(0xFFF4F8EA),
  ),
  toneAmber: Tone(
    a: Color(0xFF4B3414),
    b: Color(0xFF3D2C16),
    accent: Color(0xFFF2B44D),
    solidA: Color(0xFFE89E0A),
    solidB: Color(0xFFC77800),
    ink: Color(0xFFFBE3BC),
    inkSoft: Color(0xFFE0B97E),
    onSolid: Color(0xFFFFF9EE),
  ),
  toneNeutral: Tone(
    a: Color(0xFF3A2E25),
    b: Color(0xFF2E241D),
    accent: Color(0xFFC2AE9D),
    solidA: Color(0xFF8B7766),
    solidB: Color(0xFF6A5849),
    ink: Color(0xFFE6D8CA),
    inkSoft: Color(0xFFB5A292),
    onSolid: Color(0xFFFFF8F2),
  ),
);

/// Zima (dark): tmavá purpurová a světle modrá na hlubokém zimním podkladu.
const AppPalette kWinterDarkPalette = AppPalette(
  dark: true,
  bg: Color(0xFF14101B),
  surface: Color(0xFF1F1929),
  blue: Color(0xFFB378C9),
  ink: Color(0xFFF2ECF8),
  muted: Color(0xFFA396B5),
  track: Color(0xFF2F263D),
  faint: Color(0xFF635678),
  offBg: Color(0xFF261F33),
  offBorder: Color(0xFF382E4A),
  inactShieldBg: Color(0xFF2F263D),
  inactShieldTxt: Color(0xFFA396B5),
  actShieldTxt: Color(0xFFFFFFFF),
  purpleA: Color(0xFFC076D1),
  purpleB: Color(0xFF8A499C),
  toneBlue: Tone(
    a: Color(0xFF382047),
    b: Color(0xFF2B1A3A),
    accent: Color(0xFFD09AE6),
    solidA: Color(0xFF9C5BB5),
    solidB: Color(0xFF753B8C),
    ink: Color(0xFFF4E6FA),
    inkSoft: Color(0xFFD5B6E3),
    onSolid: Color(0xFFFCF6FF),
  ),
  toneGreen: Tone(
    a: Color(0xFF1B3A35),
    b: Color(0xFF172F2C),
    accent: Color(0xFF6AC4B2),
    solidA: Color(0xFF348776),
    solidB: Color(0xFF206355),
    ink: Color(0xFFD7F5EE),
    inkSoft: Color(0xFF9FD9CD),
    onSolid: Color(0xFFF0FAF7),
  ),
  toneAmber: Tone(
    a: Color(0xFF1C354D),
    b: Color(0xFF172A3E),
    accent: Color(0xFF7CC0FA),
    solidA: Color(0xFF4B94D6),
    solidB: Color(0xFF2A70B0),
    ink: Color(0xFFDCEEFF),
    inkSoft: Color(0xFFA5D2FA),
    onSolid: Color(0xFFF2F8FF),
  ),
  toneNeutral: Tone(
    a: Color(0xFF2E273B),
    b: Color(0xFF241E30),
    accent: Color(0xFFB7AEC9),
    solidA: Color(0xFF7D758F),
    solidB: Color(0xFF5E5670),
    ink: Color(0xFFE7E2F2),
    inkSoft: Color(0xFFB8B0C9),
    onSolid: Color(0xFFFAF9FC),
  ),
);

/// Vánoční (dark): hluboký teplý švestkový podklad (#430541), zářivá purpurová, teplá jedlová a pomeranč.
const AppPalette kChristmasDarkPalette = AppPalette(
  dark: true,
  bg: Color(0xFF160812),
  surface: Color(0xFF240F1E),
  blue: Color(0xFFD96EC9),
  ink: Color(0xFFF8EEF3),
  muted: Color(0xFFB397A8),
  track: Color(0xFF361A2E),
  faint: Color(0xFF6E4862),
  offBg: Color(0xFF2B1324),
  offBorder: Color(0xFF422138),
  inactShieldBg: Color(0xFF361A2E),
  inactShieldTxt: Color(0xFFB397A8),
  actShieldTxt: Color(0xFFFFFFFF),
  purpleA: Color(0xFFA32B93),
  purpleB: Color(0xFF6B0F61),
  toneBlue: Tone(
    a: Color(0xFF430541),
    b: Color(0xFF30082B),
    accent: Color(0xFFE887DA),
    solidA: Color(0xFFA32B93),
    solidB: Color(0xFF6B0F61),
    ink: Color(0xFFFAE6F6),
    inkSoft: Color(0xFFE0AED8),
    onSolid: Color(0xFFFFF5FC),
  ),
  toneGreen: Tone(
    a: Color(0xFF223B1B),
    b: Color(0xFF1A2E14),
    accent: Color(0xFF82C96B),
    solidA: Color(0xFF4A8C38),
    solidB: Color(0xFF2E6120),
    ink: Color(0xFFDEF7D5),
    inkSoft: Color(0xFFAEDB9E),
    onSolid: Color(0xFFF3FAF0),
  ),
  toneAmber: Tone(
    a: Color(0xFF472712),
    b: Color(0xFF381E0E),
    accent: Color(0xFFED7E1F),
    solidA: Color.fromARGB(255, 220, 118, 28),
    solidB: Color(0xFFC45B0C),
    ink: Color(0xFFFFE4C9),
    inkSoft: Color(0xFFE6B587),
    onSolid: Color(0xFFFFF8EE),
  ),
  toneNeutral: Tone(
    a: Color(0xFF361E2E),
    b: Color(0xFF291623),
    accent: Color(0xFFC7ACB9),
    solidA: Color(0xFF8A6C7B),
    solidB: Color(0xFF664E5B),
    ink: Color(0xFFF0E2E9),
    inkSoft: Color(0xFFC7ACB9),
    onSolid: Color(0xFFFAF7F8),
  ),
);

/// Převod systémového / tapetového [ColorScheme] (Material You) na [AppPalette].
AppPalette paletteFromColorScheme(ColorScheme scheme, {required bool dark}) {
  final fallback = dark ? kClassicDarkPalette : kClassicLightPalette;
  final bg = scheme.surface;
  final surface =
      dark
          ? Color.lerp(scheme.surfaceContainerLow, Colors.white, 0.03)!
          : Color.lerp(scheme.surface, Colors.white, 0.75)!;
  final ink = scheme.onSurface;
  final muted = scheme.onSurfaceVariant;
  final blue = scheme.primary;
  final track = scheme.surfaceContainerHighest;
  final faint = scheme.outlineVariant;
  final offBg = scheme.surfaceContainerLow;
  final offBorder = scheme.outlineVariant;

  Tone buildTone(Color seed, Color container, Color onContainer) {
    return Tone(
      a: container,
      b: container,
      accent: seed,
      solidA: seed,
      solidB: seed,
      ink: onContainer,
      inkSoft: Color.lerp(onContainer, ink, 0.35)!,
      onSolid: dark ? Colors.black : Colors.white,
    );
  }

  return AppPalette(
    dark: dark,
    bg: bg,
    surface: surface,
    blue: blue,
    ink: ink,
    muted: muted,
    track: track,
    faint: faint,
    offBg: offBg,
    offBorder: offBorder,
    inactShieldBg: track,
    inactShieldTxt: muted,
    actShieldTxt: scheme.onPrimary,
    purpleA: scheme.tertiary,
    purpleB: scheme.secondary,
    toneBlue: buildTone(
      scheme.primary,
      scheme.primaryContainer,
      scheme.onPrimaryContainer,
    ),
    toneGreen: buildTone(
      scheme.secondary,
      scheme.secondaryContainer,
      scheme.onSecondaryContainer,
    ),
    toneAmber: buildTone(
      scheme.tertiary,
      scheme.tertiaryContainer,
      scheme.onTertiaryContainer,
    ),
    toneNeutral: buildTone(
      scheme.outline,
      scheme.surfaceContainerHigh,
      scheme.onSurface,
    ),
  );
}

/// Světlá a tmavá paleta jednoho schématu.
class _Scheme {
  final AppPalette light;
  final AppPalette dark;
  const _Scheme(this.light, this.dark);
}

/// Registr schémat: každá hodnota [AppThemeId] musí mít řádek.
/// U [AppThemeId.material] se používá [paletteForDynamic] s tapetovým ColorScheme.
const Map<AppThemeId, _Scheme> _schemes = {
  AppThemeId.classic: _Scheme(kClassicLightPalette, kClassicDarkPalette),
  AppThemeId.autumn: _Scheme(kAutumnLightPalette, kAutumnDarkPalette),
  AppThemeId.winter: _Scheme(kWinterLightPalette, kWinterDarkPalette),
  AppThemeId.material: _Scheme(kClassicLightPalette, kClassicDarkPalette),
  AppThemeId.christmas: _Scheme(kChristmasLightPalette, kChristmasDarkPalette),
};

/// Poslední schémata z tapety (Material You). Nastavuje je main.dart, aby je
/// viděl i náhled v nastavení; null = zařízení tapetové barvy nenabízí.
ColorScheme? dynamicLightScheme;
ColorScheme? dynamicDarkScheme;

// Cache: stejné schéma vrací stejný objekt, takže `identical` v main.dart
// pozná, že se nic nezměnilo (jinak by se celá aplikace překreslovala při
// každé změně v controlleru).
final Map<bool, (ColorScheme, AppPalette)> _dynamicCache = {};

AppPalette _dynamicPalette(ColorScheme scheme, bool dark) {
  final hit = _dynamicCache[dark];
  if (hit != null && hit.$1 == scheme) return hit.$2;
  final p = paletteFromColorScheme(scheme, dark: dark);
  _dynamicCache[dark] = (scheme, p);
  return p;
}

AppPalette paletteFor(
  AppThemeId id, {
  required bool dark,
  ColorScheme? dynamicScheme,
}) {
  if (id == AppThemeId.material) {
    final scheme =
        dynamicScheme ?? (dark ? dynamicDarkScheme : dynamicLightScheme);
    if (scheme != null) return _dynamicPalette(scheme, dark);
  }
  final s = _schemes[id] ?? _schemes[AppThemeId.classic]!;
  return dark ? s.dark : s.light;
}

/// Má se použít tmavý režim? [system] je jas systému (telefonu).
bool resolveDark(AppBrightness mode, Brightness system) => switch (mode) {
  AppBrightness.system => system == Brightness.dark,
  AppBrightness.light => false,
  AppBrightness.dark => true,
};

/// Právě používaná paleta. Mění se při přepnutí schématu nebo režimu
/// a při změně jasu systému (main.dart).
AppPalette palette = kClassicLightPalette;

/// Původní názvy zůstávají, jen už nejsou `const`, ale čtou aktuální paletu.
Color get kBg => palette.bg;
Color get kSurface => palette.surface;

/// Podklad pruhů průběhu (ve světlých paletách šedá 300).
Color get kBarTrack => palette.dark ? palette.track : Colors.grey[300]!;
Color get kBlue => palette.blue;
Color get kInk => palette.ink;
Color get kMuted => palette.muted;
Color get kTrack => palette.track;
Color get kFaint => palette.faint;
Color get kOffBg => palette.offBg;
Color get kOffBorder => palette.offBorder;
Tone get kToneBlue => palette.toneBlue;
Tone get kToneGreen => palette.toneGreen;
Tone get kToneAmber => palette.toneAmber;
Tone get kToneNeutral => palette.toneNeutral;
Color get kInactShieldBg => palette.inactShieldBg;
Color get kInactShieldTxt => palette.inactShieldTxt;
Color get kAactShieldTxt => palette.actShieldTxt;

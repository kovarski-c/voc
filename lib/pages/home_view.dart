import 'package:material_ui/material_ui.dart';

import '../services/settings_store.dart';
import '../services/study_session.dart';
import '../study_controller.dart';
import '../theme.dart';
import '../models/level.dart';
import '../widgets/course_flag.dart';
import '../widgets/level_shield.dart';
import '../widgets/tip_card.dart';
import '../widgets/two_tone_progress_bar.dart';
import '../widgets/week_chart.dart';

/// Domovská stránka: přepínač jazyka, celkový pokrok, počty, směr karet a tři režimy.
/// Neposouvá se, pokud se obsah vejde na displej.
class HomeView extends StatelessWidget {
  final StudyController c;
  final void Function(StudyMode mode) onStart;
  final VoidCallback onOpenSettings;
  final VoidCallback onChangeCourse;
  final VoidCallback onOpenStats;

  const HomeView({
    super.key,
    required this.c,
    required this.onStart,
    required this.onChangeCourse,
    required this.onOpenStats,
    required this.onOpenSettings,
  });

  @override
  Widget build(BuildContext context) {
    final s = c.session;
    final due = s.dueCount;
    final learning = s.learningCount;
    final unseen = s.unseenCount;
    final total = c.totalWords;
    final learned = c.learnedCount;
    final solid = c.solidCount;
    final percent = total == 0 ? 0 : (learned * 100 / total).round();

    final bothEnabled = due + learning + unseen > 0;
    final reviewEnabled = learned > 0;
    final learnEnabled = learning + unseen > 0;

    final isChristmasTheme =
        identical(palette, kChristmasLightPalette) ||
        identical(palette, kChristmasDarkPalette);

    final reviewSubtitle =
        due > 0
            ? '$due k opakování'
            : (learned > 0
                ? 'Fronta je prázdná, procvičit předčasně'
                : 'Zatím není co opakovat');
    final learnSubtitle =
        learnEnabled
            ? (due >= StudySession.reviewBatch
                ? '$learning v učení · $unseen nových · nejdřív opakuj ($due čeká)'
                : '$learning v učení · $unseen nových')
            : 'Žádná další slova';

    return SafeArea(
      bottom: false,
      child: LayoutBuilder(
        builder:
            (context, constraints) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Header(
                        c: c,
                        onTap: onChangeCourse,
                        onOpenStats: onOpenStats,
                      ),
                      const SizedBox(height: 8),

                      if (c.settings.showTips) ...[
                        const SizedBox(height: 12),
                        TipCard(tip: c.dailyTip),
                      ],
                      const SizedBox(height: 12),
                      _ProgressCard(
                        learned: learned,
                        solid: solid,
                        total: total,
                        percent: percent,
                        reviewedToday: c.reviewedToday,
                        learnedToday: c.learnedToday,
                        newGoal: c.newWordsGoal,
                        levels: c.levels,
                        level: c.currentLevel,
                        studied: c.badgeCount,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _StatPill(
                              value: c.reviewedToday,
                              value2: c.dueTotalToday,
                              label: 'zopakováno',
                              tone: kToneGreen,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _StatPill(
                              value: c.learnedToday,
                              value2: c.newWordsGoal,
                              label: 'naučeno',
                              tone: kToneAmber,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _StatPill(
                              value: learning,
                              value2: null,
                              label: 'v učení',
                              tone: kToneBlue,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Padding(
                        padding: const EdgeInsets.only(left: 4, bottom: 8),
                        child: Row(
                          children: [
                            Text(
                              'Která strana karty je první',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: kMuted,
                              ),
                            ),
                            InkResponse(
                              onTap:
                                  () => _showDirectionHelp(
                                    context,
                                    c,
                                    onOpenSettings,
                                  ),
                              radius: 16,
                              child: Padding(
                                padding: const EdgeInsets.all(6),
                                child: Icon(
                                  Icons.help_outline_rounded,
                                  size: 18,
                                  color: kMuted,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      _DirectionPicker(c: c),
                      const SizedBox(height: 20),
                      _ModeCard(
                        title: 'Opakování a učení',
                        subtitle:
                            '$due k opakování, pak nová slova po pěticích',
                        icon: Icons.play_arrow_rounded,
                        tone: kToneBlue,
                        emphasized: true,
                        onTap:
                            bothEnabled ? () => onStart(StudyMode.both) : null,
                      ),
                      const SizedBox(height: 12),
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: _ModeCard(
                                title: 'Jen opakování',
                                subtitle: reviewSubtitle,
                                icon: Icons.replay_rounded,
                                tone: kToneGreen,
                                onTap:
                                    reviewEnabled
                                        ? () => onStart(StudyMode.reviewOnly)
                                        : null,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _ModeCard(
                                title: 'Jen učení',
                                subtitle: learnSubtitle,
                                icon: Icons.school_rounded,
                                tone: kToneAmber,
                                onTap:
                                    learnEnabled
                                        ? () => onStart(StudyMode.learnOnly)
                                        : null,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      WeekChart(
                        history: c.lastDays(187),
                        goal: c.dailyGoal,
                        newGoal: c.newWordsGoal,
                      ),
                      SizedBox(height: 14),
                      if (isChristmasTheme) ...[
                        const SizedBox(height: 14),
                        Image.asset('assets/images/advent.png'),
                      ],
                    ],
                  ),
                ),
              ),
            ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final StudyController c;
  final VoidCallback onTap;
  final VoidCallback onOpenStats;
  const _Header({
    required this.c,
    required this.onTap,
    required this.onOpenStats,
  });

  @override
  Widget build(BuildContext context) {
    final streak = c.streak;
    final done = c.doneToday;
    final goal = c.dailyGoal;
    final reached = done >= goal;
    return Row(
      children: [
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: Container(
              decoration: BoxDecoration(
                color: kSurface,
                borderRadius: BorderRadius.circular(26),
                boxShadow: softShadow(),
              ),
              child: Material(
                type: MaterialType.transparency,
                borderRadius: BorderRadius.circular(26),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  borderRadius: BorderRadius.circular(26),
                  onTap: onTap,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 9, 10, 9),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CourseFlag(course: c.course, width: 30, height: 21),
                        const SizedBox(width: 10),
                        Flexible(
                          child: Text(
                            c.course.backLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: kInk,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(Icons.expand_more_rounded, color: kMuted),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Tooltip(
          message: 'Dnešní cíl: $done / $goal karet',
          child: Container(
            width: 46,
            height: 46,
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: kSurface,
              shape: BoxShape.circle,
              boxShadow: softShadow(),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox.expand(
                  child: CircularProgressIndicator(
                    value: (done / goal).clamp(0.0, 1.0),
                    strokeWidth: 4.5,
                    strokeCap: StrokeCap.round,
                    backgroundColor: kTrack,
                    color: reached ? kToneGreen.solidA : kToneBlue.accent,
                  ),
                ),
                reached
                    ? Icon(
                      Icons.check_rounded,
                      size: 18,
                      color: kToneGreen.solidA,
                    )
                    : Text(
                      '$done',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        Tooltip(
          message: 'Série dní (nejdelší: ${c.bestStreak})',
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onOpenStats,
            child: Container(
            height: 46,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: kSurface,
              borderRadius: BorderRadius.circular(23),
              boxShadow: softShadow(),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.local_fire_department_rounded,
                  size: 24,
                  color: streak > 0 ? kToneAmber.solidB : kFaint,
                ),
                const SizedBox(width: 2),
                Text(
                  '$streak',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: streak > 0 ? kInk : kMuted,
                  ),
                ),
              ],
            ),
          ),
          ),
        ),
      ],
    );
  }
}

class _ProgressCard extends StatelessWidget {
  final int learned;
  final int solid;
  final int total;
  final int percent;
  final int reviewedToday;
  final int learnedToday;
  final int newGoal;
  final List<LevelStep> levels;
  final LevelStep? level;
  final int studied;

  const _ProgressCard({
    required this.learned,
    required this.solid,
    required this.total,
    required this.percent,
    required this.reviewedToday,
    required this.learnedToday,
    required this.newGoal,
    required this.levels,
    required this.level,
    required this.studied,
  });

  @override
  Widget build(BuildContext context) {
    final darkColor =
        level?.dark ?? Color.lerp(kToneBlue.inkSoft, kTrack, 0.3)!;
    final lightColor = Color.lerp(darkColor, kTrack, 0.5)!;
    // přechod pruhu = barvy štítu aktuální úrovně (light -> dark)
    final startColor = level?.light ?? Color.lerp(darkColor, kTrack, 0.3)!;
    final paleStart = Color.lerp(startColor, kTrack, 0.5)!;
    String _slov(int n) =>
        n == 1 ? 'slovo' : (n >= 2 && n <= 4 ? 'slova' : 'slov');

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: kSurface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: softShadow(),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$studied',
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w800,
                  height: 1.0,
                  color: kInk,
                ),
              ),
              const SizedBox(width: 6),
              Padding(
                padding: const EdgeInsets.only(bottom: 3),
                child: Text(
                  studied == learned
                      ? 'z $total ${_slov(studied)}'
                      : '${_slov(studied)} naučeno',
                  style: TextStyle(fontSize: 15, color: kMuted),
                ),
              ),

              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  gradient: kToneBlue.soft(0.7),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$percent %',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: kToneBlue.ink,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          LevelScale(
            levels: levels,
            learned: learned,
            total: total,
            bar: TwoToneProgressBar(
              light: total == 0 ? 0 : learned / total,
              dark: total == 0 ? 0 : solid / total,
              lightColor: paleStart,
              lightColorEnd: lightColor,
              darkColor: darkColor,
              darkColorEnd: startColor,
              height: 12,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(height: 2),
          Row(
            children: [
              _Dot(darkColor),
              const SizedBox(width: 6),
              Text(
                'pevně zvládnuto $solid',
                style: TextStyle(fontSize: 12, color: kMuted),
              ),
              const SizedBox(width: 14),
              _Dot(lightColor),
              const SizedBox(width: 6),
              Text(
                'znám $learned z $total',
                style: TextStyle(fontSize: 12, color: kMuted),
              ),
              const Spacer(),
            ],
          ),
        ],
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  final Color color;
  const _Dot(this.color);

  @override
  Widget build(BuildContext context) => Container(
    width: 9,
    height: 9,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}

class _StatPill extends StatelessWidget {
  final int value;
  final int? value2;
  final String label;
  final Tone tone;
  const _StatPill({
    required this.value,
    required this.value2,
    required this.label,
    required this.tone,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: kSurface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: softShadow(0.05),
      ),
      child: Column(
        children: [
          Text(
            value2 == null ? '$value' : '$value / $value2',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: tone.accent,
            ),
          ),
          const SizedBox(height: 2),
          Text(label, style: TextStyle(fontSize: 12, color: kMuted)),
        ],
      ),
    );
  }
}

/// Vlastní přepínač: všechny tři možnosti mají stejnou šířku a text uprostřed.
/// Vysvětlení režimu "Automaticky" s odkazem do nastavení.
void _showDirectionHelp(
  BuildContext context,
  StudyController c,
  VoidCallback onOpenSettings,
) {
  final pct = (c.cs.nativeFrontProb * 100).round();
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: kBg,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder:
        (ctx) => SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Automaticky',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: kInk,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Strana karty se mění podle toho, kde ve slově jsi:\n\n'
                '• Nové slovo: napoprvé se ukáže ${c.course.backLabel} '
                '(poznat slovo), podruhé ${c.course.frontLabel} (vybavit si '
                'slovo).\n'
                '• Dál a při opakování je to náhodné: ${c.course.frontLabel} '
                'je první v $pct\u00A0% případů, jinak ${c.course.backLabel}.\n\n'
                'Pokud chceš, aby se první ukazovala jen jedna strana, vyber ji přímo v přepínači.',
                style: TextStyle(fontSize: 14.5, color: kMuted, height: 1.4),
              ),
              const SizedBox(height: 14),
              TextButton.icon(
                onPressed: () {
                  Navigator.pop(ctx);
                  onOpenSettings();
                },
                icon: const Icon(Icons.tune_rounded, size: 18),
                label: Text('Změnit poměr v nastavení (nyní $pct\u00A0%)'),
              ),
            ],
          ),
        ),
  );
}

class _DirectionPicker extends StatelessWidget {
  final StudyController c;
  const _DirectionPicker({required this.c});

  @override
  Widget build(BuildContext context) {
    final options = <DirectionMode, String>{
      DirectionMode.auto: 'Automaticky',
      DirectionMode.nativeFront: c.course.frontLabel,
      DirectionMode.learnedFront: c.course.backLabel,
    };
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: kTrack,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          for (final e in options.entries)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => c.setDirectionMode(e.key),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  height: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    // Neaktivní výplň má barvu podkladu (neprůhledná), jinak by
                    // při animaci stín prosvítal a problikl by tmavě.
                    color: c.cs.directionMode == e.key ? kSurface : kTrack,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow:
                        c.cs.directionMode == e.key ? softShadow(0.08) : null,
                  ),
                  child: Text(
                    e.value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight:
                          c.cs.directionMode == e.key
                              ? FontWeight.w700
                              : FontWeight.w500,
                      color: c.cs.directionMode == e.key ? kInk : kMuted,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Karta s režimem procvičování: měkký přechod ve výplni a světlý vnitřní okraj.
/// Hlavní režim je přes celou šířku, vlevo kruh se sytým přechodem; ostatní jsou
/// menší dlaždice (ikona nahoře, pod ní text), dvě vedle sebe.
/// Po stisku se karta lehce zmenší.
class _ModeCard extends StatefulWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Tone tone;
  final bool emphasized;
  final VoidCallback? onTap;

  const _ModeCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.tone,
    required this.onTap,
    this.emphasized = false,
  });

  @override
  State<_ModeCard> createState() => _ModeCardState();
}

class _ModeCardState extends State<_ModeCard> {
  static Color get _offBg => kOffBg;
  static Color get _offAccent => kFaint;
  static Color get _offBorder => kOffBorder;

  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final w = widget;
    final tone = w.tone;
    final enabled = w.onTap != null;
    final big = w.emphasized;
    final radius = BorderRadius.circular(big ? 24 : 20);
    final accent = enabled ? tone.accent : _offAccent;
    final titleColor = enabled ? tone.ink : kMuted;
    final subColor = enabled ? tone.inkSoft : kMuted;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final titleText = Text(
      w.title,
      style: TextStyle(
        fontSize: big ? 20 : 16,
        fontWeight: FontWeight.w700,
        color: titleColor,
      ),
    );
    final subText = Text(
      w.subtitle,
      maxLines: big ? 2 : 4,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(fontSize: 12.5, color: subColor),
    );

    final Widget content =
        big
            ? Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: enabled ? tone.solid : null,
                    color: enabled ? null : _offAccent,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.play_arrow_rounded,
                    color: enabled ? tone.onSolid : _offBg,
                    size: 34,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [titleText, const SizedBox(height: 2), subText],
                  ),
                ),
              ],
            )
            : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(w.icon, color: accent, size: 26),
                const SizedBox(height: 14),
                titleText,
                const SizedBox(height: 2),
                subText,
              ],
            );

    return AnimatedScale(
      scale: enabled && _pressed ? 0.97 : 1.0,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      child: Container(
        decoration: BoxDecoration(
          gradient: enabled ? tone.soft() : null,
          color: enabled ? null : _offBg,
          borderRadius: radius,
          border: Border.all(
            color:
                enabled
                    ? (isDark
                        ? tone.accent.withValues(alpha: 0)
                        : kSurface.withValues(alpha: 0))
                    : _offBorder,
            width: 1.5,
          ),
        ),
        child: Material(
          type: MaterialType.transparency,
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            borderRadius: radius,
            onTap: w.onTap,
            onHighlightChanged: (v) => setState(() => _pressed = v),
            child: Padding(
              padding:
                  big
                      ? const EdgeInsets.symmetric(horizontal: 18, vertical: 20)
                      : const EdgeInsets.fromLTRB(14, 14, 14, 16),
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}

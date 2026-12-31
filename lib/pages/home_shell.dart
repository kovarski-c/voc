import 'package:material_ui/material_ui.dart';

import '../models/course.dart';
import '../services/settings_store.dart';
import '../services/study_session.dart';
import '../services/year_summary.dart';
import '../study_controller.dart';
import '../theme.dart';
import '../widgets/achievement_dialog.dart';
import '../widgets/app_bottom_bar.dart';
import 'home_view.dart';
import 'placement_page.dart';
import 'session_views.dart';
import 'settings_page.dart';
import 'stats_page.dart';
import 'word_list_page.dart';
import 'year_summary_page.dart';

/// Hlavní kostra aplikace se spodní lištou: domů / karty / slova / statistiky /
/// nastavení.
class HomeShell extends StatefulWidget {
  final StudyController controller;
  final VoidCallback onChangeCourse;
  final VoidCallback? onBackToLanguage;

  final List<Course> courses;

  const HomeShell({
    super.key,
    required this.courses,
    required this.controller,
    required this.onChangeCourse,
    this.onBackToLanguage,
  });

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> with WidgetsBindingObserver {
  static const int _home = 0;
  static const int _cards = 1;
  static const int _words = 2;
  static const int _stats = 3;
  static const int _settings = 4;

  int _tab = _home;
  bool _celebrating = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onController);
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (widget.controller.needsPlacement) {
        _maybeAskPlacement();
      } else {
        await _maybeExplainExclude();
        _maybeShowSummary();
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _maybeShowSummary();
  }

  /// Samo se otevře jednou, od 31. 12. do 31. 1., a jen když se nic neděje.
  void _maybeShowSummary() {
    final c = widget.controller;
    if (!mounted || c.needsPlacement || c.phase != Phase.idle) return;
    if (!(ModalRoute.of(context)?.isCurrent ?? false)) return;
    if (!YearSummary.inWindow() || !YearSummary.available(c.streakStore)) return;
    if (c.settings.seenSummaryYear == YearSummary.year()) return;
    _openSummary();
  }

  void _openSummary() {
    final c = widget.controller;
    c.settings.seenSummaryYear = YearSummary.year();
    SettingsStore.save(c.settings);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder:
            (_) => YearSummaryPage(controller: c, courses: widget.courses),
      ),
    );
  }

  /// Jednou (nový uživatel i po aktualizaci) vysvětlí rozdíl Umím / Neučit.
  Future<void> _maybeExplainExclude() async {
    final c = widget.controller;
    if (!mounted || c.needsPlacement || c.settings.seenExcludeHelp) return;
    c.markExcludeHelpSeen();
    await showDialog<void>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            backgroundColor: kSurface,
            title: const Text('Přidali jsme tlačítko Neučit'),
            content: const Text(
              'U nového slova teď máš tři možnosti:\n\n'
              '• Naučit: slovo se zařadí do učení.\n'
              '• Umím: slovo znáš, ale v opakování se ti občas ukáže.\n'
              '• Neučit: slovo už neuvidíš a nepočítá se do pokroku. '
              'Vrátit ho můžeš v seznamu slov.\n\n'
              'Tipy k učení najdeš pod žárovkou v učení.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Rozumím'),
              ),
            ],
          ),
    );
  }

  /// Při prvním otevření kurzu bez pokroku nabídne výběr úrovně / test.
  void _maybeAskPlacement() {
    final c = widget.controller;
    if (!mounted || !c.needsPlacement) return;
    Navigator.of(context)
        .push(
          MaterialPageRoute<void>(
            fullscreenDialog: true,
            builder:
                (_) => PlacementPage(
                  controller: c,
                  firstRun: true,
                  onBackToLanguage: widget.onBackToLanguage,
                ),
          ),
        )
        .then((_) {
          if (mounted) _maybeExplainExclude();
        });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.controller.removeListener(_onController);
    super.dispose();
  }

  void _onController() {
    // Když relace skončí (např. "Skončit" na mezi-obrazovce), vrátí se uživatel domů.
    if (_tab == _cards && widget.controller.phase == Phase.idle && mounted) {
      setState(() => _tab = _home);
    }
    _maybeCelebrate();
  }

  /// Úspěchy se oslaví jen mezi dávkami (mezi-obrazovka nebo domů), ne uprostřed karet.
  void _maybeCelebrate() {
    final c = widget.controller;
    if (_celebrating || !c.hasAchievements) return;
    if (c.phase != Phase.idle && c.phase != Phase.interlude) return;
    final list = c.takeAchievements();
    _celebrating = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) {
        _celebrating = false;
        return;
      }
      await showAchievements(context, c, list);
      _celebrating = false;
      _maybeCelebrate();
    });
  }

  void _select(int i) {
    final c = widget.controller;
    // Klepnutí na Karty spustí výchozí režim, pokud právě žádná relace neběží.
    if (i == _cards && c.phase == Phase.idle) c.start(StudyMode.both);
    setState(() => _tab = i);
  }

  /// Ikonka úprav na kartě: otevře slovo v seznamu.
  void _openWord(int key) {
    widget.controller.requestOpenWord(key);
    setState(() => _tab = _words);
  }

  void _start(StudyMode mode) {
    widget.controller.start(mode);
    setState(() => _tab = _cards);
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    return Scaffold(
      backgroundColor: kBg,
      body: IndexedStack(
        index: _tab,
        children: [
          ListenableBuilder(
            listenable: c,
            builder:
                (_, _) => HomeView(
                  c: c,
                  onStart: _start,
                  onChangeCourse: widget.onChangeCourse,
                  onOpenSettings: () => setState(() => _tab = _settings),
                  onOpenStats: () => setState(() => _tab = _stats),
                ),
          ),
          ListenableBuilder(
            listenable: c,
            builder: (_, _) {
              switch (c.phase) {
                case Phase.idle:
                  return const SizedBox.shrink();
                case Phase.interlude:
                  return SafeArea(child: InterludeView(c: c));
                case Phase.reviewing:
                case Phase.learning:
                  return PracticeView(c: c, onOpenWord: _openWord);
              }
            },
          ),
          WordListPage(controller: c),
          StatsPage(controller: c, onOpenSummary: _openSummary),
          SettingsPage(controller: c, onChangeCourse: widget.onChangeCourse),
        ],
      ),
      bottomNavigationBar: AppBottomBar(index: _tab, onTap: _select),
    );
  }
}

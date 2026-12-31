import 'package:material_ui/material_ui.dart';

import '../services/year_summary.dart';
import '../study_controller.dart';
import '../theme.dart';
import '../widgets/streak_card.dart';
import '../widgets/vocab_chart.dart';
import '../widgets/week_chart.dart';

/// Pokročilé statistiky: série (týden / kalendář), růst slovní zásoby a graf
/// posledních dní s historií.
class StatsPage extends StatelessWidget {
  final StudyController controller;
  final VoidCallback onOpenSummary;
  const StatsPage({
    super.key,
    required this.controller,
    required this.onOpenSummary,
  });

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return ListenableBuilder(
      listenable: c,
      builder:
          (_, _) => SafeArea(
            bottom: false,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              children: [
                Text(
                  'Statistiky',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: kInk,
                  ),
                ),
                const SizedBox(height: 16),
                if (YearSummary.available(c.streakStore)) ...[
                  FilledButton(
                    onPressed: onOpenSummary,
                    child: Text('Roční shrnutí ${YearSummary.year()}'),
                  ),
                  const SizedBox(height: 16),
                ],
                if (c.settings.streakTarget > 0) ...[
                  Text(
                    'Předsevzetí: série ${c.streak} / '
                    '${c.settings.streakTarget} dní',
                    style: TextStyle(color: kInk, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 16),
                ],
                StreakCard(controller: c),
                const SizedBox(height: 16),
                VocabChart(
                  series: c.vocabSeries,
                  baseline: c.vocabBase,
                  total: c.learnedCount,
                ),
                const SizedBox(height: 16),
                WeekChart(
                  history: c.lastDays(1460),
                  grains: true,
                  goal: c.dailyGoal,
                  newGoal: c.newWordsGoal,
                ),
              ],
            ),
          ),
    );
  }
}

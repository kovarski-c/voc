import 'dart:math' as math;

import '../models/card_progress.dart';
import '../models/course.dart';
import '../models/level.dart';
import 'levels.dart';
import 'motivation.dart';
import 'progress_store.dart';
import 'scheduler.dart';
import 'settings_store.dart';
import 'streak_store.dart';

/// Roční čísla jednoho kurzu.
class CourseYear {
  late Course course;
  int learned = 0, reviewed = 0, activeDays = 0;
  double perDay = 0, perActiveDay = 0;
  List<int> growth = const [];
  List<String> levels = const [];
  List<int> badges = const [];
  LevelStep? next;
  int? daysToNext;
  List<({String word, String meaning, int lapses})> hardest = const [];
}

/// Výpočet ročního shrnutí. Nic neukládá.
class YearSummary {
  static const int minDays = 7;
  static final DateTime _epoch = DateTime.utc(2020, 1, 1);

  static int _day(DateTime utc) => utc.difference(_epoch).inDays;
  static int _firstDay(int y) => _day(DateTime.utc(y, 1, 1));
  static int _lastDay(int y) => _day(DateTime.utc(y, 12, 31));

  /// Shrnovaný rok: 31. 12. už ten končící, jinak předchozí.
  static int year([DateTime? now]) {
    final d = Scheduler.studyDate(now ?? DateTime.now());
    return d.month == 12 && d.day == 31 ? d.year : d.year - 1;
  }

  /// Od 31. 12. do 31. 1. se shrnutí otevírá samo.
  static bool inWindow([DateTime? now]) {
    final d = Scheduler.studyDate(now ?? DateTime.now());
    return (d.month == 12 && d.day == 31) || d.month == 1;
  }

  static Iterable<int> _streakDays(StreakStore s, int y) =>
      s.days.keys.where((d) => d >= _firstDay(y) && d <= _lastDay(y));

  static bool available(StreakStore s) =>
      _streakDays(s, year()).where((d) => s.days[d] == 1).length >= minDays;

  static int activeDays(StreakStore s) =>
      _streakDays(s, year()).where((d) => s.days[d] == 1).length;

  /// Nejdelší série v roce (zmrazené dny ji nepřeruší ani neprodlouží).
  static int longestStreak(StreakStore s) {
    final days = _streakDays(s, year()).toList()..sort();
    var best = 0, run = 0;
    int? prev;
    for (final d in days) {
      if (prev == null || d != prev + 1) run = 0;
      if (s.days[d] == 1) run++;
      best = math.max(best, run);
      prev = d;
    }
    return best;
  }

  /// Měsíc (1..12) s nejvíce kartami ve všech kurzech, nebo null.
  static int? bestMonth(Iterable<ProgressStore> stores) {
    final y = year();
    final sum = <int, int>{};
    for (final s in stores) {
      for (final e in s.history.entries) {
        final date = _epoch.add(Duration(days: e.key));
        if (date.year != y) continue;
        sum[date.month] = (sum[date.month] ?? 0) + e.value[0] + e.value[1];
      }
    }
    if (sum.isEmpty) return null;
    return sum.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
  }

  static CourseYear forCourse(
    Course course,
    ProgressStore store,
    CourseSettings cs,
  ) {
    final y = year();
    final first = _firstDay(y), last = _lastDay(y);
    final today = Scheduler.studyDayNumber(DateTime.now());
    bool visible(int k) =>
        course.has(k) && !(cs.hideVulgar && course.isVulgar(k));

    final out = CourseYear()..course = course;
    var after = 0; // naučeno po konci shrnovaného roku
    int? firstActive;
    var recent = 0; // naučeno za posledních 30 dní
    for (final e in store.history.entries) {
      final d = e.key, h = e.value;
      if (d > today - 30) recent += h[1];
      if (d > last) after += h[1];
      if (d < first || d > last || h[0] + h[1] == 0) continue;
      out.learned += h[1];
      out.reviewed += h[0];
      out.activeDays++;
      firstActive = firstActive == null ? d : math.min(firstActive, d);
    }
    if (firstActive != null) {
      out.perDay = out.learned / (math.min(today, last) - firstActive + 1);
      out.perActiveDay = out.learned / out.activeDays;
    }

    final vocabDays =
        store.vocab.keys.where((d) => d >= first && d <= last).toList()..sort();
    out.growth = [
      for (final d in vocabDays)
        math.max(0, store.vocab[d]! - store.vocabBase),
    ];

    final known =
        store.cards.entries
            .where((e) => e.value.stage == CardStage.review && visible(e.key))
            .length;

    // Zisky bez uloženého roku se pro 2026 (první rok) dopočítají z počtů.
    bool gained(int? saved, int threshold, int now) {
      if (saved != null) return saved == y;
      if (y != 2026) return false;
      final end = now - after;
      return threshold > end - out.learned && threshold <= end;
    }

    out.levels = [
      for (final l in course.levels)
        if (store.levelCodes.contains(l.code) &&
            gained(store.levelYears[l.code], l.threshold, known))
          l.code,
    ];
    out.badges = [
      for (final m in Motivation.milestones)
        if (store.badges.contains(m) &&
            gained(store.badgeYears[m], m, known - store.badgeBase))
          m,
    ];

    final total = course.keys.where(visible).length;
    out.next = Levels.next(Levels.reachable(course.levels, total), known);
    if (out.next != null && recent > 0) {
      final days = ((out.next!.threshold - known) * 30 / recent).ceil();
      if (days <= 730) out.daysToNext = days;
    }

    final lapsed =
        store.cards.entries
            .where((e) => e.value.lapses > 0 && visible(e.key))
            .toList()
          ..sort((a, b) => b.value.lapses.compareTo(a.value.lapses));
    out.hardest = [
      for (final e in lapsed.take(3))
        (
          word: course.back(e.key),
          meaning: course.front(e.key),
          lapses: e.value.lapses,
        ),
    ];
    return out;
  }
}

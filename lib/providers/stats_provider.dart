import 'dart:async';

import 'package:flutter/material.dart';

import '../models/user_stats.dart';
import '../services/auth_service.dart';
import '../services/stats_service.dart';

// StatsProvider: the study numbers (streak, accuracy, cards per day).
// Home, Session Complete and Statistics all read it.
class StatsProvider extends ChangeNotifier {
  final StatsService _service = StatsService();
  StreamSubscription? _authSubscription;
  StreamSubscription? _statsSubscription;

  String? _userId;
  UserStats _stats = UserStats();
  bool _isLoading = true;
  String? _error;

  UserStats get stats => _stats;
  bool get isLoading => _isLoading;
  String? get error => _error;

  StatsProvider() {
    _authSubscription = AuthService().authChanges().listen((user) {
      _statsSubscription?.cancel();
      _userId = user?.uid;
      _stats = UserStats();
      _error = null;
      if (user == null) {
        _isLoading = false;
        notifyListeners();
        return;
      }
      _isLoading = true;
      notifyListeners();
      _statsSubscription = _service.watchStats(user.uid).listen(
        (stats) {
          _stats = stats;
          _isLoading = false;
          _error = null;
          notifyListeners();
        },
        onError: (e) {
          _isLoading = false;
          _error = 'Could not load your statistics.';
          notifyListeners();
        },
      );
    });
  }

  // Day as text, like "2026-12-07".
  static String dayKey(DateTime day) {
    final m = day.month.toString().padLeft(2, '0');
    final d = day.day.toString().padLeft(2, '0');
    return '${day.year}-$m-$d';
  }

  // Called after every answer in a review session, so Leave Early loses nothing.
  // Adds 1 review (and 1 correct if it wasn't "Again") and updates the streak.
  Future<void> recordAnswer(bool isCorrect) async {
    // Stats not loaded yet (or failed): saving now would erase the old numbers.
    if (_isLoading || _error != null || _userId == null) return;
    final today = dayKey(DateTime.now());
    final yesterday = dayKey(DateTime.now().subtract(const Duration(days: 1)));

    int streak = _stats.streak;
    if (_stats.lastStudyDay == today) {
      // already studied today: streak stays the same
    } else if (_stats.lastStudyDay == yesterday) {
      streak = streak + 1; // studied yesterday too
    } else {
      streak = 1; // first day, or the streak was broken
    }

    final counts = {..._stats.dailyCounts}; // a copy of the map
    counts[today] = (counts[today] ?? 0) + 1;

    final newStats = UserStats(
      name: _stats.name,
      totalReviews: _stats.totalReviews + 1,
      correctReviews: isCorrect ? _stats.correctReviews + 1 : _stats.correctReviews,
      streak: streak,
      lastStudyDay: today,
      dailyCounts: counts,
    );
    await _service.saveStats(_userId!, newStats);
  }

  // The streak to show: 0 if the last study day was before yesterday.
  int get currentStreak {
    final today = dayKey(DateTime.now());
    final yesterday = dayKey(DateTime.now().subtract(const Duration(days: 1)));
    if (_stats.lastStudyDay == today || _stats.lastStudyDay == yesterday) return _stats.streak;
    return 0;
  }

  // Cards reviewed on each of the last 7 days (oldest first), for the bar chart.
  List<int> lastSevenDays() {
    final result = <int>[];
    for (int i = 6; i >= 0; i--) {
      final day = dayKey(DateTime.now().subtract(Duration(days: i)));
      result.add(_stats.dailyCounts[day] ?? 0);
    }
    return result;
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    _statsSubscription?.cancel();
    super.dispose();
  }
}

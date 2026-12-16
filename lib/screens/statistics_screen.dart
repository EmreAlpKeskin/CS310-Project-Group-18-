// Page 11, Statistics: cards reviewed in the last 7 days, cards learned, accuracy, streak.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app_colors.dart';
import '../app_spacing.dart';
import '../app_text_styles.dart';
import '../providers/card_provider.dart';
import '../providers/stats_provider.dart';
import '../widgets/common_widgets.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final stats = context.watch<StatsProvider>();
    final cards = context.watch<CardProvider>();

    // Loading and error states.
    if (stats.isLoading || cards.isLoading) {
      return const PageContent(title: 'Statistics', children: [LoadingBox()]);
    }
    final error = stats.error ?? cards.error;
    if (error != null) {
      return PageContent(
          title: 'Statistics', children: [MessageBox(Icons.error_outline, error, isError: true)]);
    }

    // Bar heights: the biggest day is 110 high, the others are scaled to it.
    final days = stats.lastSevenDays();
    int max = 0;
    for (final count in days) {
      if (count > max) max = count;
    }
    final learned = cards.cards.where((card) => card.isLearned).length;

    return PageContent(title: 'Statistics', children: [
      // Empty state: nothing reviewed yet.
      if (stats.stats.totalReviews == 0)
        const MessageBox(Icons.bar_chart, 'No reviews yet. Study a deck to see your stats.'),
      const Text('Cards reviewed, last 7 days'),
      const SizedBox(height: AppSpacing.small),
      // Bar chart: 7 bars, one per day, today on the right.
      SizedBox(
        height: 140,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: days.map((count) => Bar(max == 0 ? 2.0 : count * 110 / max, count)).toList(),
        ),
      ),
      const SizedBox(height: AppSpacing.medium),
      Card(
        child: ListTile(
          leading: const Icon(Icons.school, color: AppColors.primary),
          title: const Text('Cards learned'),
          trailing: Text('$learned', style: AppTextStyles.title),
        ),
      ),
      Card(
        child: ListTile(
          leading: const Icon(Icons.check_circle, color: AppColors.primary),
          title: const Text('All-time accuracy'),
          trailing: Text('${stats.stats.accuracy}%', style: AppTextStyles.title),
        ),
      ),
      Card(
        child: ListTile(
          leading: const Icon(Icons.local_fire_department, color: AppColors.streak),
          title: const Text('Daily streak'),
          trailing: Text('${stats.currentStreak}', style: AppTextStyles.title),
        ),
      ),
    ]);
  }
}

// Bar: one blue bar of the chart, with the number of cards above it.
class Bar extends StatelessWidget {
  final double height;
  final int count;
  const Bar(this.height, this.count, {super.key});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text('$count', style: const TextStyle(fontSize: 12)),
          Container(
            height: height,
            margin: const EdgeInsets.symmetric(horizontal: 4), // gap between bars
            color: AppColors.primary,
          ),
        ],
      ),
    );
  }
}

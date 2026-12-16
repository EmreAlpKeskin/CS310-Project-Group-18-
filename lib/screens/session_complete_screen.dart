// Page 10, Session Complete: results of the review that just ended, and the streak.
// ReviewScreen shows this when the last card is answered.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app_colors.dart';
import '../app_spacing.dart';
import '../app_text_styles.dart';
import '../providers/stats_provider.dart';
import '../widgets/common_widgets.dart';

class SessionCompleteScreen extends StatelessWidget {
  final int reviewed; // cards reviewed in this session
  final int correct; // answers that were not "Again"
  final void Function() onKeepGoing; // starts a new review

  const SessionCompleteScreen({super.key, required this.reviewed, required this.correct, required this.onKeepGoing});

  @override
  Widget build(BuildContext context) {
    // Don't divide by 0 if nothing was reviewed.
    final accuracy = reviewed == 0 ? 0 : (correct * 100 / reviewed).round();
    // The streak comes from Firestore through StatsProvider.
    final streak = context.watch<StatsProvider>().currentStreak;

    return PageContent(title: 'Session Complete', children: [
      const SizedBox(height: 40),
      const Center(child: Icon(Icons.star, color: AppColors.trophy, size: 80)),
      Center(child: Text(reviewed == 0 ? 'No cards reviewed' : 'GOOD JOB!', style: AppTextStyles.big)),
      const SizedBox(height: 35),
      // Two results side by side: accuracy and number of cards.
      Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
        Column(children: [Text('$accuracy%', style: AppTextStyles.big), const Text('Session accuracy')]),
        Column(children: [Text('$reviewed', style: AppTextStyles.big), const Text('Cards')]),
      ]),
      const SizedBox(height: AppSpacing.large),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Icon(Icons.local_fire_department, color: AppColors.streak),
        const SizedBox(width: 8),
        Text('$streak day streak', style: AppTextStyles.normal),
      ]),
      const SizedBox(height: 40),
      // Close the review and go back to the page it was opened from.
      ActionButton('Done', onPressed: () => Navigator.pop(context)),
      const SizedBox(height: 12),
      // Start a new review with the cards that are due now.
      ActionButton('Keep Going :)', onPressed: onKeepGoing),
    ]);
  }
}

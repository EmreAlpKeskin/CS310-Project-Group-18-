import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app_colors.dart';
import '../app_spacing.dart';
import '../app_text_styles.dart';
import '../providers/card_provider.dart';
import '../providers/deck_provider.dart';
import '../providers/stats_provider.dart';
import '../widgets/common_widgets.dart';
import 'deck_list_screen.dart';
import 'review_screen.dart';

// Page 4, Home: streak, cards due today and the user's decks (all from Firestore).
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // watch: this page redraws when decks, cards or stats change.
    final deckData = context.watch<DeckProvider>();
    final cardData = context.watch<CardProvider>();
    final statsData = context.watch<StatsProvider>();

    final name = statsData.stats.name;
    final dueCount = cardData.dueCards().length;

    // The decks part: loading, error, empty or the list.
    Widget decksPart;
    if (deckData.isLoading) {
      decksPart = const LoadingBox();
    } else if (deckData.error != null) {
      decksPart = MessageBox(Icons.error_outline, deckData.error!, isError: true);
    } else if (deckData.decks.isEmpty) {
      decksPart = const MessageBox(Icons.style, 'No decks yet. Go to Decks and create one!');
    } else {
      decksPart = Column(children: deckData.decks.map((deck) => DeckTile(deck, onHome: true)).toList());
    }

    return PageContent(title: 'Home', children: [
      Text(name.isEmpty ? 'Welcome to Lexicodeck!' : 'Welcome, $name!', style: AppTextStyles.title),
      const SizedBox(height: AppSpacing.medium),
      // Streak card: fire icon + streak from Firestore.
      Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.page),
          child: Row(children: [
            const Icon(Icons.local_fire_department, color: AppColors.streak, size: 38),
            const SizedBox(width: 12),
            Expanded(child: Text('${statsData.currentStreak} day streak', style: AppTextStyles.normal)),
          ]),
        ),
      ),
      const SizedBox(height: AppSpacing.small),
      // Review all due cards from every deck.
      ActionButton(
        dueCount == 0 ? 'No cards due' : 'Review due cards ($dueCount)',
        onPressed: dueCount == 0 ? null : () => openPage(context, const ReviewScreen()),
      ),
      const SizedBox(height: AppSpacing.medium),
      Row(children: [
        const Expanded(child: Text('Your decks', style: AppTextStyles.title)),
        TextButton(onPressed: () => openPage(context, const DeckListScreen()), child: const Text('See all')),
      ]),
      decksPart,
    ]);
  }
}

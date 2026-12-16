import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app_spacing.dart';
import '../app_text_styles.dart';
import '../models/flashcard.dart';
import '../providers/card_provider.dart';
import '../providers/stats_provider.dart';
import '../widgets/common_widgets.dart';
import 'session_complete_screen.dart';

// Page 9, Review Session: shows the due cards one by one.
// Each answer (Again/Hard/Okay/Easy) is saved to the card in Firestore.
class ReviewScreen extends StatefulWidget {
  final String? deckId; // null = due cards from all decks
  const ReviewScreen({super.key, this.deckId});

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  // The cards of this session. We take them once, so the list doesn't
  // change while we review (each answer changes the card in Firestore).
  List<Flashcard>? sessionCards;
  int index = 0; // which card we are on
  int correct = 0; // answers that were not "Again"
  bool revealed = false; // false = answer hidden
  bool saving = false; // true while an answer is being saved
  bool finished = false; // true = show the results (Session Complete)

  // Keep Going: start again with the cards that are due now.
  void restart() {
    setState(() {
      sessionCards = null;
      index = 0;
      correct = 0;
      revealed = false;
      saving = false;
      finished = false;
    });
  }

  // Saves the answer, then shows the next card or Session Complete.
  Future<void> answer(String rating) async {
    if (saving) return; // a fast double tap would save the answer twice
    final cards = sessionCards!;
    setState(() {
      saving = true;
    });
    // Read the providers here, before the awaits.
    final cardData = context.read<CardProvider>();
    final statsData = context.read<StatsProvider>();
    try {
      // 1. Save the answer to the card (next due date).
      await cardData.reviewCard(cards[index], rating);
      // 2. Add it to the stats right away, so Leave Early loses nothing.
      await statsData.recordAnswer(rating != 'Again');
    } catch (e) {
      if (!mounted) return;
      showMessage(context, 'Could not save your answer. Check your internet.');
      setState(() {
        saving = false;
      });
      return;
    }
    if (rating != 'Again') correct = correct + 1;
    if (!mounted) return;

    if (index + 1 < cards.length) {
      // Next card.
      setState(() {
        index = index + 1;
        revealed = false;
        saving = false;
      });
    } else {
      // Last card: every answer is already saved, so show the results.
      setState(() {
        saving = false;
        finished = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final cardData = context.watch<CardProvider>();

    if (finished) {
      return SessionCompleteScreen(reviewed: sessionCards!.length, correct: correct, onKeepGoing: restart);
    }

    // Loading or error: we can't start the session yet.
    if (sessionCards == null) {
      if (cardData.isLoading) {
        return const PageContent(title: 'Review Session', children: [LoadingBox()]);
      }
      if (cardData.error != null) {
        return PageContent(
          title: 'Review Session',
          children: [MessageBox(Icons.error_outline, cardData.error!, isError: true)],
        );
      }
      sessionCards = cardData.dueCards(deckId: widget.deckId); // take the due cards once
    }

    final cards = sessionCards!;
    // Empty: nothing to review.
    if (cards.isEmpty) {
      return PageContent(title: 'Review Session', children: [
        const MessageBox(Icons.check_circle_outline, 'No cards are due. Come back later or add new cards!'),
        ActionButton('Go back', onPressed: () => Navigator.pop(context)),
      ]);
    }

    final card = cards[index];
    return PageContent(title: 'Review Session', children: [
      Center(child: Text('${index + 1}/${cards.length}', style: AppTextStyles.normal)),
      const SizedBox(height: AppSpacing.large),
      const Center(child: Text('Guess!', style: AppTextStyles.title)),
      const SizedBox(height: 15),
      // The card with the word.
      Card(
        child: SizedBox(
          height: 140,
          child: Center(child: Text(card.word, style: AppTextStyles.logo, textAlign: TextAlign.center)),
        ),
      ),
      const SizedBox(height: 15),
      // If revealed: translation, example and rating buttons. If not: Reveal button.
      revealed
          ? Column(children: [
              Text('Translation: ${card.translation}', style: AppTextStyles.normal),
              Text(card.example), // empty if the card has no example
              const SizedBox(height: AppSpacing.medium),
              saving
                  ? const LoadingBox()
                  : Wrap(spacing: 8, runSpacing: 8, children: [
                      ElevatedButton(onPressed: () => answer('Again'), child: const Text('Again')),
                      ElevatedButton(onPressed: () => answer('Hard'), child: const Text('Hard')),
                      ElevatedButton(onPressed: () => answer('Okay'), child: const Text('Okay')),
                      ElevatedButton(onPressed: () => answer('Easy'), child: const Text('Easy')),
                    ]),
            ])
          : ActionButton('Reveal', onPressed: () {
              setState(() {
                revealed = true;
              });
            }),
      const SizedBox(height: AppSpacing.large),
      // Leave Early: answers given so far are already saved (cards and stats).
      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Leave Early')),
    ]);
  }
}

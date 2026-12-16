// Page 6, Deck Detail: the cards of one deck, the bin deletes a card from Firestore.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app_colors.dart';
import '../app_spacing.dart';
import '../app_text_styles.dart';
import '../models/flashcard.dart';
import '../providers/card_provider.dart';
import '../providers/deck_provider.dart';
import '../widgets/common_widgets.dart';
import 'add_card_screen.dart';
import 'create_deck_screen.dart';
import 'review_screen.dart';

class DeckDetailScreen extends StatelessWidget {
  final String deckId; // the deck that was tapped
  const DeckDetailScreen({super.key, required this.deckId});

  // One flashcard as a Card: word, translation, edit and delete buttons.
  Widget cardTile(BuildContext context, Flashcard card) {
    return Card(
      child: ListTile(
        title: Text(card.word),
        subtitle: Text(card.translation),
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          // Pencil: opens the form to edit this card.
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => openPage(context, AddCardScreen(deckId: deckId, card: card)),
          ),
          // Bin: asks first, then deletes the card in Firestore.
          IconButton(
            icon: const Icon(Icons.delete_outline, color: AppColors.danger),
            onPressed: () {
              confirmDelete(context, 'Delete "${card.word}"?', () async {
                try {
                  await context.read<CardProvider>().deleteCard(card.id);
                  if (!context.mounted) return;
                  showMessage(context, 'Card deleted');
                } catch (e) {
                  if (!context.mounted) return;
                  showMessage(context, 'Could not delete the card.');
                }
              });
            },
          ),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final deck = context.watch<DeckProvider>().deckById(deckId);
    final cardProvider = context.watch<CardProvider>();

    // The deck is gone (deleted on the Edit Deck page).
    if (deck == null) {
      return const PageContent(title: 'Deck', children: [
        MessageBox(Icons.style, 'This deck was deleted.'),
      ]);
    }

    final cards = cardProvider.cardsOfDeck(deckId);

    // Loading, error, empty or the list of cards.
    Widget content;
    if (cardProvider.isLoading) {
      content = const LoadingBox();
    } else if (cardProvider.error != null) {
      content = MessageBox(Icons.error_outline, cardProvider.error!, isError: true);
    } else if (cards.isEmpty) {
      content = const MessageBox(Icons.note_add, 'No cards yet. Add one!');
    } else {
      content = Column(children: cards.map((card) => cardTile(context, card)).toList());
    }

    return PageContent(title: deck.name, children: [
      Text('${cards.length} cards in deck', style: AppTextStyles.normal),
      const SizedBox(height: AppSpacing.medium),
      content,
      const SizedBox(height: AppSpacing.medium),
      ActionButton('+ Add Card', onPressed: () => openPage(context, AddCardScreen(deckId: deckId))),
      const SizedBox(height: AppSpacing.small),
      ActionButton('Study', onPressed: () => openPage(context, ReviewScreen(deckId: deckId))),
      TextButton(
        onPressed: () => openPage(context, CreateDeckScreen(deck: deck)),
        child: const Text('Edit Deck'),
      ),
    ]);
  }
}

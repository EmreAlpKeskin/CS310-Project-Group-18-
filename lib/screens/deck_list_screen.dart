// Page 5, Decks: list of the user's decks from Firestore.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app_spacing.dart';
import '../providers/deck_provider.dart';
import '../widgets/common_widgets.dart';
import 'create_deck_screen.dart';

class DeckListScreen extends StatelessWidget {
  const DeckListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // watch: this page redraws when the deck list changes.
    final deckProvider = context.watch<DeckProvider>();

    // Loading, error, empty or the list.
    Widget content;
    if (deckProvider.isLoading) {
      content = const LoadingBox();
    } else if (deckProvider.error != null) {
      content = MessageBox(Icons.error_outline, deckProvider.error!, isError: true);
    } else if (deckProvider.decks.isEmpty) {
      content = const MessageBox(Icons.style, 'No decks yet. Create your first deck!');
    } else {
      // One DeckTile for every deck (with the gear button).
      content = Column(children: deckProvider.decks.map((deck) => DeckTile(deck)).toList());
    }

    return PageContent(title: 'Decks', children: [
      content,
      const SizedBox(height: AppSpacing.medium),
      ActionButton('+ Create Deck', onPressed: () => openPage(context, const CreateDeckScreen())),
    ]);
  }
}

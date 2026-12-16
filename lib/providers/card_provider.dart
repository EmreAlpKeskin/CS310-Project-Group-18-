import 'dart:async';

import 'package:flutter/material.dart';

import '../models/flashcard.dart';
import '../services/auth_service.dart';
import '../services/card_service.dart';

// CardProvider: all flashcards of the logged-in user.
// Pages ask it for the cards of one deck or for the cards that are due.
class CardProvider extends ChangeNotifier {
  final CardService _service = CardService();
  StreamSubscription? _authSubscription;
  StreamSubscription? _cardSubscription;

  String? _userId;
  List<Flashcard> _cards = [];
  bool _isLoading = true;
  String? _error;

  List<Flashcard> get cards => _cards;
  bool get isLoading => _isLoading;
  String? get error => _error;

  CardProvider() {
    // When the user logs in or out, start or stop listening to their cards.
    _authSubscription = AuthService().authChanges().listen((user) {
      _cardSubscription?.cancel();
      _userId = user?.uid;
      _cards = [];
      _error = null;
      if (user == null) {
        _isLoading = false;
        notifyListeners();
        return;
      }
      _isLoading = true;
      notifyListeners();
      _cardSubscription = _service.watchCards(user.uid).listen(
        (cards) {
          _cards = cards;
          _isLoading = false;
          _error = null;
          notifyListeners();
        },
        onError: (e) {
          _isLoading = false;
          _error = 'Could not load your cards.';
          notifyListeners();
        },
      );
    });
  }

  // The cards of one deck.
  List<Flashcard> cardsOfDeck(String deckId) {
    return _cards.where((card) => card.deckId == deckId).toList();
  }

  // Cards to review now. deckId null = from all decks.
  List<Flashcard> dueCards({String? deckId}) {
    return _cards.where((card) => card.isDue && (deckId == null || card.deckId == deckId)).toList();
  }

  // Throw an error if Firestore fails; the page catches it and shows a message.
  Future<void> addCard(String deckId, String word, String translation, String example) async {
    await _service.addCard(_userId!, deckId, word, translation, example);
  }

  Future<void> editCard(Flashcard card, String word, String translation, String example) async {
    await _service.updateCard(_userId!, card.id, word, translation, example);
  }

  Future<void> deleteCard(String cardId) async {
    await _service.deleteCard(_userId!, cardId);
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    _cardSubscription?.cancel();
    super.dispose();
  }
}

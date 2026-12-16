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

  // Saves the answer from the Review Session (simple spaced repetition).
  // rating: 'Again', 'Hard', 'Okay' or 'Easy'.
  // Again: see it again now. Hard: same gap. Okay: gap x2. Easy: gap x3.
  Future<void> reviewCard(Flashcard card, String rating) async {
    int days = card.intervalDays;
    if (rating == 'Again') {
      days = 0;
    } else if (rating == 'Hard') {
      days = days < 1 ? 1 : days;
    } else if (rating == 'Okay') {
      days = days < 1 ? 1 : days * 2;
    } else {
      days = days < 1 ? 3 : days * 3;
    }
    int correct = card.correctCount;
    if (rating != 'Again') correct = correct + 1;
    final nextDue = DateTime.now().add(Duration(days: days));
    await _service.saveReview(_userId!, card.id, days, nextDue, card.reviewCount + 1, correct);
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    _cardSubscription?.cancel();
    super.dispose();
  }
}

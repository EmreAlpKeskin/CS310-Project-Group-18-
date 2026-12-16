import 'dart:async';

import 'package:flutter/material.dart';

import '../models/deck.dart';
import '../services/auth_service.dart';
import '../services/deck_service.dart';

// DeckProvider: the list of the logged-in user's decks.
// It listens to Firestore, so a deck added on one page shows up on every page.
class DeckProvider extends ChangeNotifier {
  final DeckService _service = DeckService();
  StreamSubscription? _authSubscription;
  StreamSubscription? _deckSubscription;

  String? _userId;
  List<Deck> _decks = [];
  bool _isLoading = true;
  String? _error;

  List<Deck> get decks => _decks;
  bool get isLoading => _isLoading;
  String? get error => _error;

  DeckProvider() {
    // When a user logs in, start listening to their decks. On logout, clear.
    _authSubscription = AuthService().authChanges().listen((user) {
      _deckSubscription?.cancel();
      _userId = user?.uid;
      _decks = [];
      _error = null;
      if (user == null) {
        _isLoading = false;
        notifyListeners();
        return;
      }
      _isLoading = true;
      notifyListeners();
      _deckSubscription = _service.watchDecks(user.uid).listen(
        (decks) {
          _decks = decks;
          _isLoading = false;
          _error = null;
          notifyListeners();
        },
        onError: (e) {
          _isLoading = false;
          _error = 'Could not load your decks.';
          notifyListeners();
        },
      );
    });
  }

  // Finds a deck by id (null if it was deleted).
  Deck? deckById(String id) {
    for (final deck in _decks) {
      if (deck.id == id) return deck;
    }
    return null;
  }

  // These throw an error if Firestore fails; the page catches it and shows a message.
  Future<void> addDeck(String name, String language1, String language2) async {
    await _service.addDeck(_userId!, name, language1, language2);
  }

  Future<void> updateDeck(String deckId, String name, String language1, String language2) async {
    await _service.updateDeck(_userId!, deckId, name, language1, language2);
  }

  Future<void> deleteDeck(String deckId) async {
    await _service.deleteDeck(_userId!, deckId);
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    _deckSubscription?.cancel();
    super.dispose();
  }
}

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/deck.dart';

// DeckService: create, read, update and delete decks in Firestore.
// Every user has their own decks at users/{userId}/decks.
class DeckService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // The decks collection of one user.
  CollectionReference<Map<String, dynamic>> _decks(String userId) {
    return _db.collection('users').doc(userId).collection('decks');
  }

  // READ: a stream of the user's decks, oldest first.
  // It sends a new list every time a deck is added, changed or removed.
  Stream<List<Deck>> watchDecks(String userId) {
    return _decks(userId).orderBy('createdAt').snapshots().map(
          (snapshot) => snapshot.docs.map((doc) => Deck.fromMap(doc.id, doc.data())).toList(),
        );
  }

  // CREATE: Firestore makes the id.
  Future<void> addDeck(String userId, String name, String language1, String language2) async {
    final deck = Deck(
      id: '',
      name: name,
      language1: language1,
      language2: language2,
      createdBy: userId,
      createdAt: DateTime.now(),
    );
    await _decks(userId).add(deck.toMap());
  }

  // UPDATE: change the name and languages of a deck.
  Future<void> updateDeck(String userId, String deckId, String name, String language1, String language2) async {
    await _decks(userId).doc(deckId).update({
      'name': name,
      'language1': language1,
      'language2': language2,
    });
  }

  // DELETE: remove the cards of the deck first, then the deck itself.
  Future<void> deleteDeck(String userId, String deckId) async {
    final cards = await _db
        .collection('users')
        .doc(userId)
        .collection('cards')
        .where('deckId', isEqualTo: deckId)
        .get();
    for (final card in cards.docs) {
      await card.reference.delete();
    }
    await _decks(userId).doc(deckId).delete();
  }
}

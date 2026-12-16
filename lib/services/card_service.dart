import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/flashcard.dart';

// CardService: create, read, update and delete flashcards in Firestore.
// Every user has their own cards at users/{userId}/cards.
// Each card has a deckId field that says which deck it is in.
class CardService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // The cards collection of one user.
  CollectionReference<Map<String, dynamic>> _cards(String userId) {
    return _db.collection('users').doc(userId).collection('cards');
  }

  // READ: a stream of all the user's cards. Sends a new list on every change.
  Stream<List<Flashcard>> watchCards(String userId) {
    return _cards(userId).orderBy('createdAt').snapshots().map(
          (snapshot) => snapshot.docs.map((doc) => Flashcard.fromMap(doc.id, doc.data())).toList(),
        );
  }

  // CREATE: a new card is due right away, so it shows up in the next review.
  Future<void> addCard(String userId, String deckId, String word, String translation, String example) async {
    final card = Flashcard(
      id: '',
      deckId: deckId,
      word: word,
      translation: translation,
      example: example,
      dueDate: DateTime.now(),
      createdBy: userId,
      createdAt: DateTime.now(),
    );
    await _cards(userId).add(card.toMap());
  }

  // UPDATE: new text from the edit form.
  Future<void> updateCard(String userId, String cardId, String word, String translation, String example) async {
    await _cards(userId).doc(cardId).update({
      'word': word,
      'translation': translation,
      'example': example,
    });
  }

  // UPDATE: the result of a review (when it is due next and the counts).
  Future<void> saveReview(String userId, String cardId, int intervalDays, DateTime dueDate, int reviewCount,
      int correctCount) async {
    await _cards(userId).doc(cardId).update({
      'intervalDays': intervalDays,
      'dueDate': Timestamp.fromDate(dueDate),
      'reviewCount': reviewCount,
      'correctCount': correctCount,
    });
  }

  // DELETE: removes one card.
  Future<void> deleteCard(String userId, String cardId) async {
    await _cards(userId).doc(cardId).delete();
  }
}

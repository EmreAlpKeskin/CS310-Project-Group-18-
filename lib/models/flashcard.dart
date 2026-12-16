import 'package:cloud_firestore/cloud_firestore.dart';

// Flashcard: one word card (word, translation, example sentence)
// plus the spaced repetition info: when it's due and how often it was right.
// Saved in Firestore at users/{userId}/cards/{cardId}.
class Flashcard {
  final String id; // Firestore document id
  final String deckId; // which deck it belongs to
  final String word;
  final String translation;
  final String example; // optional, empty if not given
  final DateTime dueDate; // the card shows up in reviews from this time on
  final int intervalDays; // days until the next review after a good answer
  final int reviewCount; // how many times it was reviewed
  final int correctCount; // how many of those were not "Again"
  final String createdBy; // user id of the owner
  final DateTime createdAt;

  Flashcard({
    required this.id,
    required this.deckId,
    required this.word,
    required this.translation,
    this.example = '',
    required this.dueDate,
    this.intervalDays = 0,
    this.reviewCount = 0,
    this.correctCount = 0,
    required this.createdBy,
    required this.createdAt,
  });

  // true if the card should be reviewed now.
  bool get isDue => !dueDate.isAfter(DateTime.now());

  // "Learned" = answered right at least once and not due again today.
  bool get isLearned => intervalDays >= 1;

  // Makes a Flashcard from a Firestore map. Missing fields get default values.
  factory Flashcard.fromMap(String id, Map<String, dynamic> map) {
    final due = map['dueDate'];
    final created = map['createdAt'];
    return Flashcard(
      id: id,
      deckId: map['deckId'] as String? ?? '',
      word: map['word'] as String? ?? '',
      translation: map['translation'] as String? ?? '',
      example: map['example'] as String? ?? '',
      dueDate: due is Timestamp ? due.toDate() : DateTime.now(),
      // Firestore gives numbers as num, so we turn it into an int.
      intervalDays: (map['intervalDays'] as num?)?.toInt() ?? 0,
      reviewCount: (map['reviewCount'] as num?)?.toInt() ?? 0,
      correctCount: (map['correctCount'] as num?)?.toInt() ?? 0,
      createdBy: map['createdBy'] as String? ?? '',
      createdAt: created is Timestamp ? created.toDate() : DateTime.now(),
    );
  }

  // Turns the Flashcard into a map to save in Firestore.
  Map<String, dynamic> toMap() {
    return {
      'deckId': deckId,
      'word': word,
      'translation': translation,
      'example': example,
      'dueDate': Timestamp.fromDate(dueDate),
      'intervalDays': intervalDays,
      'reviewCount': reviewCount,
      'correctCount': correctCount,
      'createdBy': createdBy,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}

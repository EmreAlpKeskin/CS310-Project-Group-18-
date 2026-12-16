import 'package:cloud_firestore/cloud_firestore.dart';

// Deck: a group of flashcards between two languages.
// Saved in Firestore at users/{userId}/decks/{deckId}.
class Deck {
  final String id; // Firestore document id
  final String name;
  final String language1; // language of the word, e.g. English
  final String language2; // language of the translation, e.g. Turkish
  final String createdBy; // user id of the owner
  final DateTime createdAt;

  Deck({
    required this.id,
    required this.name,
    required this.language1,
    required this.language2,
    required this.createdBy,
    required this.createdAt,
  });

  // Makes a Deck from a Firestore map.
  // "?? ''" gives a default, so a missing field doesn't crash the app.
  factory Deck.fromMap(String id, Map<String, dynamic> map) {
    final created = map['createdAt'];
    return Deck(
      id: id,
      name: map['name'] as String? ?? 'No name',
      language1: map['language1'] as String? ?? '',
      language2: map['language2'] as String? ?? '',
      createdBy: map['createdBy'] as String? ?? '',
      // Firestore gives a Timestamp; if it's missing we use "now".
      createdAt: created is Timestamp ? created.toDate() : DateTime.now(),
    );
  }

  // Turns the Deck into a map to save in Firestore (id is the document name, not a field).
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'language1': language1,
      'language2': language2,
      'createdBy': createdBy,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  // Link to a flag picture for the translation language.
  // Flag picture link for the deck's language.
  String get flagUrl {
    const codes = {
      'turkish': 'tr',
      'english': 'gb',
      'japanese': 'jp',
      'german': 'de',
      'french': 'fr',
      'spanish': 'es',
      'italian': 'it',
      'korean': 'kr',
      'chinese': 'cn',
      'russian': 'ru',
    };
    final code = codes[language2.trim().toLowerCase()] ?? codes[language1.trim().toLowerCase()];
    if (code == null) return ''; // unknown language: DeckTile shows an icon instead
    return 'https://flagcdn.com/w80/$code.png';
  }
}

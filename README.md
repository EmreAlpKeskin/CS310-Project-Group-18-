# Lexicodeck

A flashcard app for learning vocabulary, built with Flutter. Cards are reviewed with spaced repetition, so words you struggle with show up more often and words you know show up less.

## Group 18

- TA: Beyzagül Demir
- Step 1 coordinator: Çağan Aydınyüz

| Name | Student ID | GitHub |
|---|---|---|
| Çağan Aydınyüz | 35541 | cagkag |
| Emre Alp Keskin | 35684 | EmreAlpKeskin |
| İsmet Arda Uçar | 35512 | IridiumM |

## Step 1: Project proposal

What the app will do:

- Make decks and cards (word, translation, example sentence)
- Daily review of the cards that are due, rated Again / Hard / Okay / Easy
- Stats: cards learned, accuracy, daily streak
- Local SQLite database

If we have time: reminder notifications, CSV import/export, text-to-speech.

## Step 2.1: Wireframes

We drew wireframes for 12 screens and split them between us:

- Çağan: Welcome, Home, Review Session, Settings
- İsmet: Log In, Decks, Deck Detail, Add Card
- Emre: Sign Up, Create/Edit Deck, Session Complete, Statistics

## Step 2.2: UI implementation

We built all 12 screens from our wireframes and connected them with navigation. For now the app is only UI: it shows sample data and saves nothing. Log in, sign up and continue as a guest just open Home.

- Code: `lib/main.dart`
- Shared colors, text styles and spacing: `lib/app_colors.dart`, `lib/app_text_styles.dart`, `lib/app_spacing.dart`
- Local image: the logo on the Welcome page (`assets/images/`)
- Network images: the flags on the deck tiles
- Custom font: Poppins (`assets/fonts/`)
- Removing a card: Deck Detail page
- Forms with validation and a dialog: Add Card, Create/Edit Deck
- Dark mode: Settings page

## Step 3: Data integration

Step 3 coordinator: Çağan Aydınyüz

The app now works with real data:

- Login and sign up use **Firebase Authentication** (email and password). You stay logged in after closing the app.
- Decks, cards and study stats are saved in **Cloud Firestore**, under each user's own ID:
  - `users/{userId}`: name, email, streak, accuracy, cards reviewed per day
  - `users/{userId}/decks/{deckId}`: name, language1, language2, createdBy, createdAt
  - `users/{userId}/cards/{cardId}`: deckId, word, translation, example, dueDate, intervalDays, reviewCount, correctCount, createdBy, createdAt
- Dark mode and notifications are saved on the phone with **SharedPreferences**.
- Shared state uses **Provider** (`UserProvider`, `DeckProvider`, `CardProvider`, `StatsProvider`, `SettingsProvider`).

Folders:

- `lib/models/`: Deck, Flashcard, UserStats (with fromMap / toMap)
- `lib/services/`: the only files that talk to Firebase or SharedPreferences
- `lib/providers/`: shared app state
- `lib/screens/`: the 12 pages, plus `main_screen.dart` with the bottom bar (Home, Decks, Stats, Settings)
- `lib/widgets/`: widgets used on many pages

Who did what:

- Çağan: Firebase setup, settings (SharedPreferences), main/AuthGate, bottom bar, Welcome, Home, Review Session, Settings
- İsmet: Flashcard model, auth service, cards (create, read, update, delete), Log In, Decks, Deck Detail, Add/Edit Card
- Emre: Deck and UserStats models, decks (create, read, update, delete), stats, Sign Up, Create/Edit Deck, Session Complete, Statistics

## Running it

Flutter version: 3.35.6

```bash
git clone https://github.com/EmreAlpKeskin/CS310-Project-Group-18-
cd CS310-Project-Group-18-
flutter pub get
flutter run
```

Run it on an Android emulator or a phone with internet.

Firebase setup: nothing to do. The Firebase config (`android/app/google-services.json`) is in the repo, so the app connects to our Firebase project. Sign up with any email in the app, or use the test account given in our PDF.

The Firestore security rules are in `firestore.rules` (each user can only read and write their own data).

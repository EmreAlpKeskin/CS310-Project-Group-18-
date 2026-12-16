import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app_colors.dart';
import '../app_spacing.dart';
import '../app_text_styles.dart';
import '../models/deck.dart';
import '../providers/card_provider.dart';
import '../screens/deck_detail_screen.dart';
import '../screens/review_screen.dart';

// Opens a new page on top of the current one. The back arrow closes it.
void openPage(BuildContext context, Widget page) {
  Navigator.push(context, MaterialPageRoute(builder: (context) => page));
}

// Shows a short message at the bottom of the screen (SnackBar).
void showMessage(BuildContext context, String text) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
}

// Asks "are you sure?". If the user taps Delete, onDelete runs.
void confirmDelete(BuildContext context, String text, void Function() onDelete) {
  showDialog(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Are you sure?'),
      content: Text(text),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
        TextButton(
          onPressed: () {
            Navigator.pop(dialogContext); // close the popup
            onDelete();
          },
          child: const Text('Delete', style: TextStyle(color: AppColors.danger)),
        ),
      ],
    ),
  );
}

// PageContent: the layout every page uses.
// Top bar with the page title, then the page's widgets in a ListView.
class PageContent extends StatelessWidget {
  final String title; // text in the top bar
  final List<Widget> children; // widgets of the page

  const PageContent({super.key, required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title, style: AppTextStyles.bold)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.page),
          children: children,
        ),
      ),
    );
  }
}

// The three states of a page that loads data.
// LoadingBox: spinner while data is loading.
class LoadingBox extends StatelessWidget {
  const LoadingBox({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(AppSpacing.large),
      child: Center(child: CircularProgressIndicator()),
    );
  }
}

// MessageBox: an icon and a text. Used for "no data yet" and for errors.
class MessageBox extends StatelessWidget {
  final IconData icon;
  final String text;
  final bool isError; // red if it's an error

  const MessageBox(this.icon, this.text, {super.key, this.isError = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.large),
      child: Column(children: [
        Icon(icon, size: 48, color: isError ? AppColors.danger : Colors.grey),
        const SizedBox(height: AppSpacing.small),
        Text(text, textAlign: TextAlign.center),
      ]),
    );
  }
}

// ActionButton: the big blue full-width button.
// busy: true shows a small spinner and blocks taps (while saving).
class ActionButton extends StatelessWidget {
  final String text;
  final void Function()? onPressed;
  final bool busy;
  const ActionButton(this.text, {super.key, this.onPressed, this.busy = false});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: busy ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 15),
        ),
        child: busy
            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
            : Text(text),
      ),
    );
  }
}

// InputBox: a text field with a label and a border.
// controller: lets the page read (and fill in) the text.
// password: true hides the text with dots.
// validator: checks the text; its message is shown in red under the field.
class InputBox extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController? controller;
  final bool password;
  final TextInputType? keyboard;
  final String? Function(String?)? validator;

  const InputBox(this.label,
      {super.key, this.hint = '', this.controller, this.password = false, this.keyboard, this.validator});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        obscureText: password,
        keyboardType: keyboard,
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}

// Validator for fields that can't be empty.
String? requiredField(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'This field is required';
  }
  return null;
}

// Validator for email fields.
String? emailField(String? value) {
  if (value == null || value.trim().isEmpty) return 'Please enter your email';
  if (!value.contains('@') || !value.contains('.')) return 'This is not an email address';
  return null;
}

// DeckTile: one deck shown as a Card (flag, name, card counts).
// The counts come from CardProvider, so they change as soon as a card is added or reviewed.
// onHome: true -> play button (Review Session), false -> gear button (Deck Detail).
class DeckTile extends StatelessWidget {
  final Deck deck;
  final bool onHome;
  const DeckTile(this.deck, {super.key, this.onHome = false});

  @override
  Widget build(BuildContext context) {
    final cards = context.watch<CardProvider>();
    final total = cards.cardsOfDeck(deck.id).length;
    final due = cards.dueCards(deckId: deck.id).length;

    return Card(
      child: ListTile(
        // Network flag; if the language has no flag link, show a flag icon.
        leading: SizedBox(
          width: 40,
          height: 30,
          child: deck.flagUrl.isEmpty
              ? const Icon(Icons.flag)
              : Image.network(deck.flagUrl),
        ),
        title: Text(deck.name, style: AppTextStyles.bold),
        subtitle: Text('$total cards, $due due'),
        trailing: onHome
            ? IconButton(
                icon: const Icon(Icons.play_arrow),
                onPressed: () => openPage(context, ReviewScreen(deckId: deck.id)),
              )
            : IconButton(
                icon: const Icon(Icons.settings),
                onPressed: () => openPage(context, DeckDetailScreen(deckId: deck.id)),
              ),
      ),
    );
  }
}

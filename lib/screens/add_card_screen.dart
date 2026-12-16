// Page 8, Add Card: form to add a new card or edit one, saved in Firestore.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app_spacing.dart';
import '../models/flashcard.dart';
import '../providers/card_provider.dart';
import '../widgets/common_widgets.dart';

class AddCardScreen extends StatefulWidget {
  final String deckId; // the deck the card goes in
  final Flashcard? card; // null = new card, not null = edit this card
  const AddCardScreen({super.key, required this.deckId, this.card});

  @override
  State<AddCardScreen> createState() => _AddCardScreenState();
}

class _AddCardScreenState extends State<AddCardScreen> {
  final _formKey = GlobalKey<FormState>(); // lets us check the form
  final _wordController = TextEditingController();
  final _translationController = TextEditingController();
  final _exampleController = TextEditingController();
  bool _busy = false; // true while saving

  @override
  void initState() {
    super.initState();
    // Edit mode: fill the fields with the card's text.
    if (widget.card != null) {
      _wordController.text = widget.card!.word;
      _translationController.text = widget.card!.translation;
      _exampleController.text = widget.card!.example;
    }
  }

  @override
  void dispose() {
    _wordController.dispose();
    _translationController.dispose();
    _exampleController.dispose();
    super.dispose();
  }

  // ADD / SAVE button: check the form, then save in Firestore.
  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return; // red errors show if something is empty
    setState(() => _busy = true);
    final word = _wordController.text.trim();
    final translation = _translationController.text.trim();
    final example = _exampleController.text.trim();
    try {
      if (widget.card == null) {
        await context.read<CardProvider>().addCard(widget.deckId, word, translation, example);
      } else {
        await context.read<CardProvider>().editCard(widget.card!, word, translation, example);
      }
      if (!mounted) return;
      showMessage(context, widget.card == null ? 'Card added' : 'Card saved');
      Navigator.pop(context); // back to Deck Detail, the list updates by itself
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      showMessage(context, 'Could not save the card. Check your internet.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.card != null;
    return Form(
      key: _formKey,
      child: PageContent(title: editing ? 'Edit Card' : 'Add Card to Deck', children: [
        const SizedBox(height: AppSpacing.medium),
        InputBox('Word', hint: 'Book', controller: _wordController, validator: requiredField),
        InputBox('Translation', hint: 'Kitap', controller: _translationController, validator: requiredField),
        InputBox('In sentence example (optional)', hint: 'Example sentence', controller: _exampleController),
        const SizedBox(height: AppSpacing.page),
        ActionButton(editing ? 'SAVE' : 'ADD', busy: _busy, onPressed: _save),
      ]),
    );
  }
}

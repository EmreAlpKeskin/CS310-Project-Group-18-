// Page 7, Create/Edit Deck: saves a new deck or changes one, the bin deletes it.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app_colors.dart';
import '../app_spacing.dart';
import '../models/deck.dart';
import '../providers/deck_provider.dart';
import '../widgets/common_widgets.dart';

class CreateDeckScreen extends StatefulWidget {
  final Deck? deck; // null = new deck, not null = edit this deck
  const CreateDeckScreen({super.key, this.deck});

  @override
  State<CreateDeckScreen> createState() => _CreateDeckScreenState();
}

class _CreateDeckScreenState extends State<CreateDeckScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _language1Controller = TextEditingController();
  final _language2Controller = TextEditingController();
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    // Edit mode: fill the fields with the deck's current values.
    final deck = widget.deck;
    if (deck != null) {
      _nameController.text = deck.name;
      _language1Controller.text = deck.language1;
      _language2Controller.text = deck.language2;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _language1Controller.dispose();
    _language2Controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    final decks = context.read<DeckProvider>();
    final name = _nameController.text.trim();
    final language1 = _language1Controller.text.trim();
    final language2 = _language2Controller.text.trim();
    try {
      if (widget.deck == null) {
        await decks.addDeck(name, language1, language2); // CREATE
        if (!mounted) return;
        showMessage(context, 'Deck created');
      } else {
        await decks.updateDeck(widget.deck!.id, name, language1, language2); // UPDATE
        if (!mounted) return;
        showMessage(context, 'Deck saved');
      }
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      showMessage(context, 'Could not save the deck. Check your internet.');
    }
  }

  // DELETE: asks first, then removes the deck and its cards.
  void _delete() {
    confirmDelete(context, 'Delete this deck and all its cards?', () async {
      try {
        await context.read<DeckProvider>().deleteDeck(widget.deck!.id);
        if (!mounted) return;
        showMessage(context, 'Deck deleted');
        // Close this page and the deck's page (that deck is gone now).
        Navigator.pop(context);
        Navigator.pop(context);
      } catch (e) {
        if (!mounted) return;
        showMessage(context, 'Could not delete the deck.');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.deck != null;
    return Form(
      key: _formKey,
      child: PageContent(title: editing ? 'Edit Deck' : 'Create Deck', children: [
        const SizedBox(height: AppSpacing.medium),
        InputBox('Deck Name', hint: 'Example Deck', controller: _nameController, validator: requiredField),
        InputBox('Language 1', hint: 'English', controller: _language1Controller, validator: requiredField),
        InputBox('Language 2', hint: 'Turkish', controller: _language2Controller, validator: requiredField),
        const SizedBox(height: AppSpacing.page),
        ActionButton('SAVE', busy: _busy, onPressed: _save),
        // Bin: only when editing a deck that already exists.
        if (editing)
          IconButton(
            icon: const Icon(Icons.delete, color: AppColors.danger),
            onPressed: _delete,
          ),
      ]),
    );
  }
}

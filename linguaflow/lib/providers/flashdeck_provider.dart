import 'package:flutter/material.dart';

class Flashcard {
  final int id;
  final String front;
  final String back;

  Flashcard({required this.id, required this.front, required this.back});
}

class FlashcardDeck {
  final int id;
  final String title;
  final List<Flashcard> cards; // The actual list of cards

  FlashcardDeck({
    required this.id, 
    required this.title, 
    required this.cards, // Ensure cards are initialized
  });

  // Automatically calculates the count based on the list size
  int get cardCount => cards.length;
}

class FlashdeckProvider extends ChangeNotifier {
  // Initialize mock data with empty lists (or mock cards)
  final List<FlashcardDeck> _decks = [
  FlashcardDeck(
    id: -1, 
    title: 'Spanish Basics', 
    cards: [
      Flashcard(id: 1, front: 'Hola', back: 'Hello'),
      Flashcard(id: 2, front: 'Gracias', back: 'Thank you'),
      Flashcard(id: 3, front: '¿Cómo estás?', back: 'How are you?'),
      Flashcard(id: 4, front: 'Por favor', back: 'Please'),
      Flashcard(id: 5, front: 'Adiós', back: 'Goodbye'),
    ],
  ),
  FlashcardDeck(
    id: -2, 
    title: 'Travel Phrases', 
    cards: [
      Flashcard(id: 6, front: '¿Dónde está el baño?', back: 'Where is the bathroom?'),
      Flashcard(id: 7, front: 'La cuenta, por favor', back: 'The check, please'),
    ],
  ),
];

  int? _selectedDeckId;
  List<FlashcardDeck> get decks => _decks;
  int? get selectedDeckId => _selectedDeckId;

  int get totalCards {
    int sum = 0;
    for (final deck in _decks) {
      final parsed = int.tryParse(deck.cardCount.split(' ').first);
      if (parsed != null) sum += parsed;
    }
    return sum;
  }

  void selectDeck(int id) {
    _selectedDeckId = id;
    notifyListeners();
  }

  // *** Deck Methods ***

  void addDeck(String title) {
    final int newId = DateTime.now().millisecondsSinceEpoch;
    _decks.add(FlashcardDeck(
      id: newId, 
      title: title, 
      cards: [], // Start with an empty list
    ));
    notifyListeners();
  }

  void deleteDeck(int id) {
    _decks.removeWhere((deck) => deck.id == id);
    notifyListeners();
  }

  // *** Card Methods ***

  void addCard(int deckId, String front, String back) {
    // 1. Find the index of the deck we want to modify
    final deckIndex = _decks.indexWhere((d) => d.id == deckId);

    if (deckIndex != -1) {
      final newCard = Flashcard(
        id: DateTime.now().millisecondsSinceEpoch,
        front: front,
        back: back,
      );

      // 2. Add the card to that specific deck's list
      _decks[deckIndex].cards.add(newCard);
      
      notifyListeners(); // Updates UI everywhere
    }
  }

  void removeCard(int deckId, int cardId) {
    final deckIndex = _decks.indexWhere((d) => d.id == deckId);

    if (deckIndex != -1) {
      // Remove the specific card by its ID
      _decks[deckIndex].cards.removeWhere((c) => c.id == cardId);
      
      notifyListeners();
    }
  }
}
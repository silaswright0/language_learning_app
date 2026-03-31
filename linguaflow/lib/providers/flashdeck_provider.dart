import 'package:flutter/material.dart';
import 'package:fsrs/fsrs.dart' as fsrs;

class Flashcard {
  final int id;
  final String front;
  final String back;
  fsrs.Card studyCard;

  Flashcard({
    required this.id,
    required this.front,
    required this.back,
    fsrs.Card? studyCard,
  }) : studyCard = studyCard ?? fsrs.Card(cardId: id);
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
  final fsrs.Scheduler _scheduler = fsrs.Scheduler(
    // Just hard coded params for now, this usually updates given a users review history (learning their retention curve)
    // However, this is a little past the scope of this, for now I just used the params in their documentation (the default params)
    parameters: const [
      0.2172,
      1.1771,
      3.2602,
      16.1507,
      7.0114,
      0.57,
      2.0966,
      0.0069,
      1.5261,
      0.112,
      1.0178,
      1.849,
      0.1133,
      0.3127,
      2.2934,
      0.2191,
      3.0004,
      0.7536,
      0.3332,
      0.1437,
      0.2,
    ],
    desiredRetention: 0.9,
    learningSteps: const [Duration(minutes: 1), Duration(minutes: 10)],
    relearningSteps: const [Duration(minutes: 10)],
    maximumInterval: 36500,
    enableFuzzing: true,
  );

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
        Flashcard(
          id: 6,
          front: '¿Dónde está el baño?',
          back: 'Where is the bathroom?',
        ),
        Flashcard(
          id: 7,
          front: 'La cuenta, por favor',
          back: 'The check, please',
        ),
      ],
    ),
  ];

  int? _selectedDeckId;
  List<FlashcardDeck> get decks => _decks;
  int? get selectedDeckId => _selectedDeckId;

  int get totalCards {
    int sum = 0;
    for (final deck in _decks) {
      sum += deck.cardCount;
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
    _decks.add(
      FlashcardDeck(
        id: newId,
        title: title,
        cards: [], // Start with an empty list
      ),
    );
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

  List<Flashcard> getDueCards(int deckId) {
    final deckIndex = _decks.indexWhere((deck) => deck.id == deckId);
    final List<Flashcard> dueCards = [];

    if (deckIndex == -1) {
      return dueCards;
    }

    final now = DateTime.now().toUtc();

    for (final card in _decks[deckIndex].cards) {
      if (!card.studyCard.due.isAfter(now)) {
        dueCards.add(card);
      }
    }

    dueCards.sort((a, b) => a.studyCard.due.compareTo(b.studyCard.due));

    return dueCards;
  }

  void reviewCard(int deckId, int cardId, fsrs.Rating rating) {
    final deckIndex = _decks.indexWhere((deck) => deck.id == deckId);

    if (deckIndex == -1) {
      return;
    }

    final cardIndex = _decks[deckIndex].cards.indexWhere(
      (card) => card.id == cardId,
    );

    if (cardIndex == -1) {
      return;
    }

    final flashcard = _decks[deckIndex].cards[cardIndex];
    final result = _scheduler.reviewCard(
      flashcard.studyCard,
      rating,
      reviewDateTime: DateTime.now().toUtc(),
    );

    flashcard.studyCard = result.card;
    notifyListeners();
  }
}

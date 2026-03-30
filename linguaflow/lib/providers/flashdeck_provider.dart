import 'package:flutter/material.dart';
import 'package:linguaflow/services/supabase_backend.dart';

class Flashcard {
  final int id;
  final String front;
  final String back;

  Flashcard({required this.id, required this.front, required this.back});

  factory Flashcard.fromJson(Map<String, dynamic> json) {
    return Flashcard(
      id: json['id'] as int,
      front: json['front']?.toString() ?? '',
      back: json['back']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'front': front,
      'back': back,
    };
  }
}

class FlashcardDeck {
  final int id;
  final String title;
  final List<Flashcard> cards;

  FlashcardDeck({
    required this.id,
    required this.title,
    required this.cards,
  });

  factory FlashcardDeck.fromJson(Map<String, dynamic> json) {
    final cardMaps = (json['cards'] as List<dynamic>? ?? [])
        .map((card) => Flashcard.fromJson(Map<String, dynamic>.from(card as Map)))
        .toList();

    return FlashcardDeck(
      id: json['id'] as int,
      title: json['title']?.toString() ?? 'Untitled Deck',
      cards: cardMaps,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'cards': cards.map((card) => card.toJson()).toList(),
    };
  }

  int get cardCount => cards.length;
}

class FlashdeckProvider extends ChangeNotifier {
  FlashdeckProvider(this._backend);

  final SupabaseBackend _backend;
  final List<FlashcardDeck> _decks = [];
  String? _activeUserId;
  int? _selectedDeckId;

  List<FlashcardDeck> get decks => _decks;
  int? get selectedDeckId => _selectedDeckId;

  Future<void> setActiveUser(String? userId) async {
    if (_activeUserId == userId) {
      return;
    }

    _activeUserId = userId;
    _decks.clear();
    _selectedDeckId = null;

    if (userId == null) {
      notifyListeners();
      return;
    }

    final savedDecks = await _backend.loadFlashdecks(userId);
    if (savedDecks.isEmpty) {
      _decks.addAll(_defaultDecks());
      await _persist();
    } else {
      _decks.addAll(savedDecks.map(FlashcardDeck.fromJson));
    }

    notifyListeners();
  }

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

  Future<void> addDeck(String title) async {
    final int newId = DateTime.now().millisecondsSinceEpoch;
    _decks.add(FlashcardDeck(
      id: newId,
      title: title,
      cards: [],
    ));
    await _persist();
    notifyListeners();
  }

  Future<void> deleteDeck(int id) async {
    _decks.removeWhere((deck) => deck.id == id);
    if (_selectedDeckId == id) {
      _selectedDeckId = null;
    }
    await _persist();
    notifyListeners();
  }

  Future<void> addCard(int deckId, String front, String back) async {
    final deckIndex = _decks.indexWhere((deck) => deck.id == deckId);

    if (deckIndex == -1) {
      return;
    }

    final newCard = Flashcard(
      id: DateTime.now().millisecondsSinceEpoch,
      front: front,
      back: back,
    );

    _decks[deckIndex].cards.add(newCard);
    await _persist();
    notifyListeners();
  }

  Future<void> removeCard(int deckId, int cardId) async {
    final deckIndex = _decks.indexWhere((deck) => deck.id == deckId);

    if (deckIndex == -1) {
      return;
    }

    _decks[deckIndex].cards.removeWhere((card) => card.id == cardId);
    await _persist();
    notifyListeners();
  }

  List<FlashcardDeck> _defaultDecks() {
    return [
      FlashcardDeck(
        id: -1,
        title: 'Spanish Basics',
        cards: [
          Flashcard(id: 1, front: 'Hola', back: 'Hello'),
          Flashcard(id: 2, front: 'Gracias', back: 'Thank you'),
          Flashcard(id: 3, front: 'Como estas?', back: 'How are you?'),
          Flashcard(id: 4, front: 'Por favor', back: 'Please'),
          Flashcard(id: 5, front: 'Adios', back: 'Goodbye'),
        ],
      ),
      FlashcardDeck(
        id: -2,
        title: 'Travel Phrases',
        cards: [
          Flashcard(id: 6, front: 'Donde esta el bano?', back: 'Where is the bathroom?'),
          Flashcard(id: 7, front: 'La cuenta, por favor', back: 'The check, please'),
        ],
      ),
    ];
  }

  Future<void> _persist() async {
    final userId = _activeUserId;
    if (userId == null) {
      return;
    }

    await _backend.saveFlashdecks(
      userId,
      _decks.map((deck) => deck.toJson()).toList(),
    );
  }
}

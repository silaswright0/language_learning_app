import 'package:flutter/material.dart';
import 'package:fsrs/fsrs.dart' as fsrs;
import 'package:linguaflow/services/supabase_backend.dart';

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

  factory Flashcard.fromJson(Map<String, dynamic> json) {
    final rawStudyCard = json['studyCard'];
    return Flashcard(
      id: json['id'] as int,
      front: json['front']?.toString() ?? '',
      back: json['back']?.toString() ?? '',
      studyCard: rawStudyCard is Map
          ? fsrs.Card.fromMap(Map<String, dynamic>.from(rawStudyCard))
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'front': front,
      'back': back,
      'studyCard': studyCard.toMap(),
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

  int get cardCount => cards.length;

  factory FlashcardDeck.fromJson(Map<String, dynamic> json) {
    return FlashcardDeck(
      id: json['id'] as int,
      title: json['title']?.toString() ?? 'Untitled Deck',
      cards: (json['cards'] as List<dynamic>? ?? const [])
          .map((card) => Flashcard.fromJson(Map<String, dynamic>.from(card as Map)))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'cards': cards.map((card) => card.toJson()).toList(),
    };
  }
}

class FlashdeckProvider extends ChangeNotifier {
  FlashdeckProvider(this._backend);

  final SupabaseBackend _backend;
  final fsrs.Scheduler _scheduler = fsrs.Scheduler(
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

  final List<FlashcardDeck> _decks = [];
  final Map<String, int> _weeklyReviewCounts = {};
  String? _activeUserId;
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

  List<String> get weeklyReviewLabels {
    const weekdayLabels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final now = DateTime.now();
    return List<String>.generate(7, (index) {
      final day = DateTime(now.year, now.month, now.day).subtract(Duration(days: 6 - index));
      return weekdayLabels[day.weekday - 1];
    });
  }

  List<double> get weeklyReviewCounts {
    final now = DateTime.now();
    return List<double>.generate(7, (index) {
      final day = DateTime(now.year, now.month, now.day).subtract(Duration(days: 6 - index));
      final key = _dateKey(day);
      return (_weeklyReviewCounts[key] ?? 0).toDouble();
    });
  }

  int get totalReviewsThisWeek {
    return weeklyReviewCounts.fold<int>(0, (sum, value) => sum + value.toInt());
  }

  Future<void> setActiveUser(String? userId) async {
    if (_activeUserId == userId) {
      return;
    }

    _activeUserId = userId;
    _decks.clear();
    _weeklyReviewCounts.clear();
    _selectedDeckId = null;

    if (userId == null) {
      notifyListeners();
      return;
    }

    final savedDecks = await _backend.loadFlashdecks(userId);
    final savedCounts = await _backend.loadWeeklyReviews(userId);

    if (savedDecks.isEmpty) {
      _decks.addAll(_defaultDecks());
    } else {
      _decks.addAll(savedDecks.map(FlashcardDeck.fromJson));
    }

    _weeklyReviewCounts.addAll(savedCounts);
    notifyListeners();
    _persist();
  }

  void selectDeck(int id) {
    _selectedDeckId = id;
    notifyListeners();
  }

  void addDeck(String title) {
    final newId = DateTime.now().millisecondsSinceEpoch;
    _decks.add(
      FlashcardDeck(
        id: newId,
        title: title,
        cards: [],
      ),
    );
    notifyListeners();
    _persist();
  }

  void deleteDeck(int id) {
    _decks.removeWhere((deck) => deck.id == id);
    if (_selectedDeckId == id) {
      _selectedDeckId = null;
    }
    notifyListeners();
    _persist();
  }

  void addCard(int deckId, String front, String back) {
    final deckIndex = _decks.indexWhere((deck) => deck.id == deckId);
    if (deckIndex == -1) {
      return;
    }

    _decks[deckIndex].cards.add(
      Flashcard(
        id: DateTime.now().millisecondsSinceEpoch,
        front: front,
        back: back,
      ),
    );

    notifyListeners();
    _persist();
  }

  void removeCard(int deckId, int cardId) {
    final deckIndex = _decks.indexWhere((deck) => deck.id == deckId);
    if (deckIndex == -1) {
      return;
    }

    _decks[deckIndex].cards.removeWhere((card) => card.id == cardId);
    notifyListeners();
    _persist();
  }

  List<Flashcard> getDueCards(int deckId) {
    final deckIndex = _decks.indexWhere((deck) => deck.id == deckId);
    final dueCards = <Flashcard>[];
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

    final cardIndex = _decks[deckIndex].cards.indexWhere((card) => card.id == cardId);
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
    _recordReview();
    notifyListeners();
    _persist();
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

  void _recordReview() {
    final key = _dateKey(DateTime.now());
    _weeklyReviewCounts[key] = (_weeklyReviewCounts[key] ?? 0) + 1;

    final cutoff = DateTime.now().subtract(const Duration(days: 60));
    _weeklyReviewCounts.removeWhere((date, _) {
      final parsed = DateTime.tryParse(date);
      return parsed != null && parsed.isBefore(cutoff);
    });
  }

  String _dateKey(DateTime date) {
    final normalized = DateTime(date.year, date.month, date.day);
    return normalized.toIso8601String().split('T').first;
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
    await _backend.saveWeeklyReviews(userId, _weeklyReviewCounts);
  }
}


import 'package:flutter/material.dart';

class FlashcardDeck {
  final int id;
  final String title;
  final String cardCount;

  FlashcardDeck({required this.id, required this.title, required this.cardCount});
}

// this class stores flashdeck data
class FlashdeckProvider extends ChangeNotifier {
    
    final List<FlashcardDeck> _decks = [
    FlashcardDeck(id: -1, title: 'Spanish Basics', cardCount: '45 Cards'),
    FlashcardDeck(id: -2, title: 'Travel Phrases', cardCount: '30 Cards'),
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

  void addDeck(String title) {
    // Generate a custom ID using the current timestamp
    final int newId = DateTime.now().millisecondsSinceEpoch;
    
    _decks.add(FlashcardDeck(
      id: newId, 
      title: title, 
      cardCount: '0 Cards',
    ));
    
    notifyListeners();
  }

  void deleteDeck(int id) {
    _decks.removeWhere((deck) => deck.id == id);
    notifyListeners();
  }

}
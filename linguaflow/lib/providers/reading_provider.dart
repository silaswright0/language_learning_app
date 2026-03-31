import 'package:flutter/material.dart';
import 'package:linguaflow/providers/lesson_class.dart';


class ReadingProvider extends ChangeNotifier {
  int _currentSectionIndex = 0;
  WordToken? _selectedWordToken;
  Sentence? _selectedSentenceObject;
  bool _isPlaying = false;
  final double _playbackProgress = 0.3;

  // Object Getters
  int get currentSectionIndex => _currentSectionIndex;
  WordToken? get selectedWordToken => _selectedWordToken;
  Sentence? get selectedSentenceObject => _selectedSentenceObject;
  bool get isPlaying => _isPlaying;
  double get playbackProgress => _playbackProgress;

  // String Getters
  /// Returns the raw text of the selected word, or null if nothing is selected.
  String? get selectedWord => _selectedWordToken?.original;

  /// Returns the full text of the selected sentence, or null if nothing is selected.
  String? get selectedSentence => _selectedSentenceObject?.fullText;

  // Methods
  void setSection(int index) {
    _currentSectionIndex = index;
    notifyListeners();
  }

  void selectWordToken(WordToken token) {
    _selectedWordToken = token;
    _selectedSentenceObject = null;
    notifyListeners();
  }

  void selectSentenceObject(Sentence sentence) {
    _selectedSentenceObject = sentence;
    _selectedWordToken = null;
    notifyListeners();
  }

  void togglePlay() {
    _isPlaying = !_isPlaying;
    notifyListeners();
  }

  void clearSelection() {
    _selectedWordToken = null;
    _selectedSentenceObject = null;
    notifyListeners();
  }
}
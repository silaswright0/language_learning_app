import 'package:flutter/material.dart';


class ReadingProvider extends ChangeNotifier {
  int _currentSectionIndex = 0;
  String? _selectedWord;
  String? _selectedSentence;
  bool _isPlaying = false;
  final double _playbackProgress = 0.3;

  int get currentSectionIndex => _currentSectionIndex;
  String? get selectedWord => _selectedWord;
  String? get selectedSentence => _selectedSentence;
  bool get isPlaying => _isPlaying;
  double get playbackProgress => _playbackProgress;

  void setSection(int index) {
    _currentSectionIndex = index;
    notifyListeners();
  }

  void selectWord(String word) {
    _selectedWord = word;
    _selectedSentence = null;
    notifyListeners();
  }

  void selectSentence(String sentence) {
    _selectedSentence = sentence;
    _selectedWord = null;
    notifyListeners();
  }

  void togglePlay() {
    _isPlaying = !_isPlaying;
    notifyListeners();
  }

  void clearSelection() {
    _selectedWord = null;
    _selectedSentence = null;
    notifyListeners();
 } 
}
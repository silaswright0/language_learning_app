import 'package:flutter/material.dart';
import 'package:linguaflow/providers/lesson_class.dart';
import 'package:linguaflow/services/supabase_backend.dart';

class ReadingProvider extends ChangeNotifier {
  ReadingProvider(this._backend);

  final SupabaseBackend _backend;
  int _currentSectionIndex = 0;
  WordToken? _selectedWordToken;
  Sentence? _selectedSentenceObject;
  bool _isPlaying = false;
  String? _activeUserId;

  int get currentSectionIndex => _currentSectionIndex;
  WordToken? get selectedWordToken => _selectedWordToken;
  Sentence? get selectedSentenceObject => _selectedSentenceObject;
  bool get isPlaying => _isPlaying;

  String? get selectedWord => _selectedWordToken?.original;
  String? get selectedSentence => _selectedSentenceObject?.fullText;

  Future<void> setActiveUser(String? userId) async {
    if (_activeUserId == userId) {
      return;
    }

    _activeUserId = userId;
    _currentSectionIndex = 0;
    _selectedWordToken = null;
    _selectedSentenceObject = null;
    _isPlaying = false;

    if (userId == null) {
      notifyListeners();
      return;
    }

    final savedState = await _backend.loadReadingState(userId);
    if (savedState != null) {
      _currentSectionIndex = savedState['currentSectionIndex'] as int? ?? 0;
      _isPlaying = savedState['isPlaying'] as bool? ?? false;
    }

    notifyListeners();
  }

  void setSection(int index) {
    _currentSectionIndex = index;
    notifyListeners();
    _persist();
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
    _persist();
  }

  void clearSelection() {
    _selectedWordToken = null;
    _selectedSentenceObject = null;
    notifyListeners();
  }

  Future<void> _persist() async {
    final userId = _activeUserId;
    if (userId == null) {
      return;
    }

    await _backend.saveReadingState(
      userId,
      {
        'currentSectionIndex': _currentSectionIndex,
        'isPlaying': _isPlaying,
      },
    );
  }
}

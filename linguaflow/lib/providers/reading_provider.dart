import 'package:flutter/material.dart';
import 'package:linguaflow/services/supabase_backend.dart';

class ReadingProvider extends ChangeNotifier {
  ReadingProvider(this._backend);

  final SupabaseBackend _backend;
  String? _activeUserId;
  int _currentSectionIndex = 0;
  String? _selectedWord;
  String? _selectedSentence;
  bool _isPlaying = false;
  double _playbackProgress = 0.3;

  int get currentSectionIndex => _currentSectionIndex;
  String? get selectedWord => _selectedWord;
  String? get selectedSentence => _selectedSentence;
  bool get isPlaying => _isPlaying;
  double get playbackProgress => _playbackProgress;

  Future<void> setActiveUser(String? userId) async {
    if (_activeUserId == userId) {
      return;
    }

    _activeUserId = userId;
    _currentSectionIndex = 0;
    _selectedWord = null;
    _selectedSentence = null;
    _isPlaying = false;
    _playbackProgress = 0.3;

    if (userId == null) {
      notifyListeners();
      return;
    }

    final savedState = await _backend.loadReadingState(userId);
    if (savedState != null) {
      _currentSectionIndex = savedState['currentSectionIndex'] as int? ?? 0;
      _selectedWord = savedState['selectedWord']?.toString();
      _selectedSentence = savedState['selectedSentence']?.toString();
      _isPlaying = savedState['isPlaying'] as bool? ?? false;
      _playbackProgress = (savedState['playbackProgress'] as num?)?.toDouble() ?? 0.3;
    } else {
      await _persist();
    }

    notifyListeners();
  }

  Future<void> setSection(int index) async {
    _currentSectionIndex = index;
    _playbackProgress = index.toDouble();
    await _persist();
    notifyListeners();
  }

  Future<void> selectWord(String word) async {
    _selectedWord = word;
    _selectedSentence = null;
    await _persist();
    notifyListeners();
  }

  Future<void> selectSentence(String sentence) async {
    _selectedSentence = sentence;
    _selectedWord = null;
    await _persist();
    notifyListeners();
  }

  Future<void> togglePlay() async {
    _isPlaying = !_isPlaying;
    await _persist();
    notifyListeners();
  }

  Future<void> clearSelection() async {
    _selectedWord = null;
    _selectedSentence = null;
    await _persist();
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
        'selectedWord': _selectedWord,
        'selectedSentence': _selectedSentence,
        'isPlaying': _isPlaying,
        'playbackProgress': _playbackProgress,
      },
    );
  }
}

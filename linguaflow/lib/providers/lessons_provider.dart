import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:linguaflow/providers/lesson_class.dart';
import 'package:linguaflow/services/supabase_backend.dart';

class LessonsProvider extends ChangeNotifier {
  LessonsProvider(this._backend);

  final SupabaseBackend _backend;
  final List<Lesson> _lessons = [];
  String? _activeUserId;

  List<Lesson> get lessons => _lessons;

  Future<void> setActiveUser(String? userId) async {
    if (_activeUserId == userId) {
      return;
    }

    _activeUserId = userId;
    _lessons.clear();

    if (userId == null) {
      notifyListeners();
      return;
    }

    final savedLessons = await _backend.loadLessons(userId);
    if (savedLessons.isEmpty) {
      _lessons.addAll(_defaultLessons());
      await _persist();
    } else {
      _lessons.addAll(savedLessons.map(Lesson.fromJson));
    }

    notifyListeners();
  }

  Future<void> addLesson(Lesson lesson) async {
    _lessons.add(lesson);
    await _persist();
    notifyListeners();
  }

  Future<void> addUploadedLesson({
    required String lessonName,
    required String fileName,
    required Uint8List bytes,
  }) async {
    final userId = _activeUserId;
    if (userId == null) {
      return;
    }

    final storagePath = await _backend.uploadMedia(
      userId: userId,
      fileName: fileName,
      bytes: bytes,
    );

    _lessons.add(
      Lesson(
        lessonName: lessonName,
        sourceType: 'storage',
        sourceValue: storagePath,
      ),
    );

    await _persist();
    notifyListeners();
  }

  Future<void> removeLesson(Lesson lesson) async {
    _lessons.remove(lesson);
    await _persist();
    notifyListeners();
  }

  Future<void> renameLesson(Lesson lesson, String newName) async {
    lesson.lessonName = newName;
    await _persist();
    notifyListeners();
  }

  List<Lesson> _defaultLessons() {
    return [
      Lesson(lessonName: 'Media 1'),
      Lesson(lessonName: 'Song 1'),
      Lesson(lessonName: 'Podcast 2'),
    ];
  }

  Future<void> _persist() async {
    final userId = _activeUserId;
    if (userId == null) {
      return;
    }

    await _backend.saveLessons(
      userId,
      _lessons.map((lesson) => lesson.toJson()).toList(),
    );
  }
}

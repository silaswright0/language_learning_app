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
  int get lessonCount => _lessons.length;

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
    _lessons.addAll(savedLessons.map(Lesson.fromJson));
    notifyListeners();
  }

  void addLesson(Lesson lesson) {
    _lessons.add(lesson);
    notifyListeners();
    _persist();
  }

  Future<void> addUploadedLesson({
    required Lesson lesson,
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

    lesson.sourceType = 'storage';
    lesson.sourceValue = storagePath;
    _lessons.add(lesson);
    notifyListeners();
    _persist();
  }

  void removeLesson(Lesson lesson) {
    _lessons.remove(lesson);
    notifyListeners();
    _persist();
  }

  void renameLesson(Lesson lesson, String newName) {
    lesson.lessonName = newName;
    notifyListeners();
    _persist();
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

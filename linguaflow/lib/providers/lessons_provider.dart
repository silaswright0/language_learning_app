import 'package:flutter/material.dart';
import 'package:linguaflow/providers/lesson_class.dart';

// this class stores all of the imported lessons that the user will have in the app
class LessonsProvider extends ChangeNotifier {
  final List<Lesson> _lessons = [
    Lesson(lessonName: "Media 1"),
    Lesson(lessonName: "Song 1"),
    Lesson(lessonName: "Podcast 2"),
  ];

  List<Lesson> get lessons => _lessons;

  void addLesson(Lesson lesson) {
    _lessons.add(lesson);
    notifyListeners();
  }

  void removeLesson(Lesson lesson) {
    _lessons.remove(lesson);
    notifyListeners();
  }

  void renameLesson(Lesson lesson, String newName) {
    lesson.lessonName = newName;
    notifyListeners();
  }
}
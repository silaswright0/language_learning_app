import 'package:flutter/material.dart';

// this class represents one lesson
// for now it has a name and text, but it may have more added later in order to store media data
class Lesson {
    String lessonName;
    String lessonText = ' ';

    Lesson({required this.lessonName});

    void setName (String name) {
        this.lessonName = name;
    }

    void setLessonText (String text) {
        this.lessonText = text;
    }
}
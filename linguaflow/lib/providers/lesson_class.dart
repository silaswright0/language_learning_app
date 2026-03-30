import 'package:flutter/material.dart';

// this class represents one lesson
// for now it has a name and text, but it may have more added later in order to store media data
class Lesson {
    String lessonName;
    String lessonText;
    String languageLabel; // this tells us what language the lesson is in

    Lesson({required this.lessonName, 
            this.lessonText =
        "El aprendizaje de idiomas es una aventura increíble que abre nuevas puertas al mundo. Cada palabra cuenta. Cuando viajas, hablar el idioma local cambia tu perspectiva por completo. Es la llave a la cultura. No tengas miedo de cometer errores. Los errores son simplemente pasos hacia la fluidez total.",
            this.languageLabel = 'es',
    });

    void setName (String name) {
        this.lessonName = name;
    }

    void setLessonText (String text) {
        this.lessonText = text;
    }

    void setLanguageLabel (String lang) {
        this.languageLabel = lang;
    }
}
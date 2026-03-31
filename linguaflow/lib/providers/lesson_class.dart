import 'package:flutter/material.dart';

/// Represents a single word or phrase with its contextual meaning.
class WordToken {
  final String original;
  final String translation;
  final String definition;

  WordToken({
    required this.original,
    required this.translation,
    required this.definition,
  });
}

/// Represents a sentence, composed of individual tokens.
class Sentence {
  final List<WordToken> tokens;
  List<Sentence> sentences = []; // Initialize as empty list

  Sentence({required this.tokens});

  // Helper to get the full raw text for display
  String get fullText => tokens.map((t) => t.original).join(' ');

  // Replaces the entire lesson content
  void setSentences(List<Sentence> data) {
    this.sentences = data;
  }

  // Add a single sentence to the end of a lesson
  void addSentence(Sentence sentence) {
    this.sentences.add(sentence);
  }
}

class Lesson {
    String lessonName;
    List<Sentence> sentences = []; // Initialize as empty list
    String languageLabel = 'es'; // this tells us what language the lesson is in

  Lesson({required this.lessonName});

  // Updates the name
  void setName(String name) => this.lessonName = name;

  // Replaces the entire lesson content
  void setSentences(List<Sentence> data) {
    this.sentences = data;
  }

  // Add a single sentence to the end of a lesson
  void addSentence(Sentence sentence) {
    this.sentences.add(sentence);
  }
}
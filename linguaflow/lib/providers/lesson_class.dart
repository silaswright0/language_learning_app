class WordToken {
  final String original;
  final String translation;
  final String definition;

  WordToken({
    required this.original,
    required this.translation,
    required this.definition,
  });

  factory WordToken.fromJson(Map<String, dynamic> json) {
    return WordToken(
      original: json['original']?.toString() ?? '',
      translation: json['translation']?.toString() ?? '',
      definition: json['definition']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'original': original,
      'translation': translation,
      'definition': definition,
    };
  }
}

class Sentence {
  final List<WordToken> tokens;
  String? _sentenceTranslation;

  Sentence({required this.tokens});

  String get fullText => tokens.map((t) => t.original).join(' ');

  String? get sentenceTranslation => _sentenceTranslation;

  void setTranslation(String translation) {
    _sentenceTranslation = translation;
  }

  factory Sentence.fromJson(Map<String, dynamic> json) {
    final tokens = (json['tokens'] as List<dynamic>? ?? const [])
        .map((token) => WordToken.fromJson(Map<String, dynamic>.from(token as Map)))
        .toList();
    final sentence = Sentence(tokens: tokens);
    final translation = json['sentenceTranslation']?.toString();
    if (translation != null && translation.isNotEmpty) {
      sentence.setTranslation(translation);
    }
    return sentence;
  }

  Map<String, dynamic> toJson() {
    return {
      'tokens': tokens.map((token) => token.toJson()).toList(),
      'sentenceTranslation': _sentenceTranslation,
    };
  }
}

class Lesson {
  Lesson({
    required this.lessonName,
    String? id,
    this.languageLabel = 'es',
    this.sourceType = 'manual',
    this.sourceValue = '',
    List<Sentence>? sentences,
  })  : id = id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        sentences = sentences ?? [];

  final String id;
  String lessonName;
  List<Sentence> sentences;
  String languageLabel;
  String sourceType;
  String sourceValue;

  void setName(String name) => lessonName = name;

  void setSentences(List<Sentence> data) {
    sentences = data;
  }

  void addSentence(Sentence sentence) {
    sentences.add(sentence);
  }

  factory Lesson.fromJson(Map<String, dynamic> json) {
    return Lesson(
      id: json['id']?.toString(),
      lessonName: json['lessonName']?.toString() ?? 'Untitled Lesson',
      languageLabel: json['languageLabel']?.toString() ?? 'es',
      sourceType: json['sourceType']?.toString() ?? 'manual',
      sourceValue: json['sourceValue']?.toString() ?? '',
      sentences: (json['sentences'] as List<dynamic>? ?? const [])
          .map((sentence) => Sentence.fromJson(Map<String, dynamic>.from(sentence as Map)))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'lessonName': lessonName,
      'languageLabel': languageLabel,
      'sourceType': sourceType,
      'sourceValue': sourceValue,
      'sentences': sentences.map((sentence) => sentence.toJson()).toList(),
    };
  }
}


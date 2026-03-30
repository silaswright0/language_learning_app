// this class represents one lesson
// for now it has a name and text, but it may have more added later in order to store media data
class Lesson {
  Lesson({
    required this.lessonName,
    String? id,
    this.lessonText = ' ',
    this.sourceType = 'manual',
    this.sourceValue = '',
  }) : id = id ?? DateTime.now().millisecondsSinceEpoch.toString();

  final String id;
  String lessonName;
  String lessonText;
  String sourceType;
  String sourceValue;

  factory Lesson.fromJson(Map<String, dynamic> json) {
    return Lesson(
      id: json['id']?.toString(),
      lessonName: json['lessonName']?.toString() ?? 'Untitled Lesson',
      lessonText: json['lessonText']?.toString() ?? ' ',
      sourceType: json['sourceType']?.toString() ?? 'manual',
      sourceValue: json['sourceValue']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'lessonName': lessonName,
      'lessonText': lessonText,
      'sourceType': sourceType,
      'sourceValue': sourceValue,
    };
  }

  void setName(String name) {
    lessonName = name;
  }

  void setLessonText(String text) {
    lessonText = text;
  }
}

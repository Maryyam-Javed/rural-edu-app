/// Content models. These mirror the downloaded "pack" manifest
/// (PRD 7.2/8) and are stored locally as raw JSON in a Hive box
/// (key = pack id) after download — the pack itself is the unit
/// of atomic download/unpack, exactly like the PRD's zip-bundle idea,
/// simplified here to a single JSON document per pack for the demo.

enum QuestionType { mcq, trueFalse, fillBlank }

QuestionType questionTypeFromString(String s) {
  switch (s) {
    case 'mcq':
      return QuestionType.mcq;
    case 'trueFalse':
      return QuestionType.trueFalse;
    case 'fillBlank':
      return QuestionType.fillBlank;
    default:
      throw ArgumentError('Unknown question type $s');
  }
}

class Question {
  final String id;
  final QuestionType type;
  final String text;
  final List<String> options; // empty for fillBlank
  final String correctAnswer; // option text, "true"/"false", or expected text

  Question({
    required this.id,
    required this.type,
    required this.text,
    required this.options,
    required this.correctAnswer,
  });

  factory Question.fromJson(Map<String, dynamic> j) => Question(
        id: j['id'],
        type: questionTypeFromString(j['type']),
        text: j['text'],
        options: (j['options'] as List? ?? []).cast<String>(),
        correctAnswer: j['correctAnswer'],
      );
}

class Quiz {
  final String id;
  final String lessonId;
  final List<Question> questions;

  Quiz({required this.id, required this.lessonId, required this.questions});

  factory Quiz.fromJson(Map<String, dynamic> j) => Quiz(
        id: j['id'],
        lessonId: j['lessonId'],
        questions:
            (j['questions'] as List).map((q) => Question.fromJson(q)).toList(),
      );
}

class Lesson {
  final String id;
  final String packId;
  final String title;
  final int order;
  final String contentMarkdown;
  final Quiz? quiz;

  Lesson({
    required this.id,
    required this.packId,
    required this.title,
    required this.order,
    required this.contentMarkdown,
    required this.quiz,
  });

  factory Lesson.fromJson(Map<String, dynamic> j, String packId) => Lesson(
        id: j['id'],
        packId: packId,
        title: j['title'],
        order: j['order'],
        contentMarkdown: j['contentMarkdown'],
        quiz: j['quiz'] != null ? Quiz.fromJson(j['quiz']) : null,
      );
}

class LessonPack {
  final String id;
  final String subject;
  final String title;
  final int version;
  final int sizeBytes;
  final List<Lesson> lessons;

  LessonPack({
    required this.id,
    required this.subject,
    required this.title,
    required this.version,
    required this.sizeBytes,
    required this.lessons,
  });

  factory LessonPack.fromJson(Map<String, dynamic> j) {
    final id = j['id'];
    return LessonPack(
      id: id,
      subject: j['subject'],
      title: j['title'],
      version: j['version'],
      sizeBytes: j['sizeBytes'] ?? 0,
      lessons: (j['lessons'] as List)
          .map((l) => Lesson.fromJson(l, id))
          .toList()
        ..sort((a, b) => a.order.compareTo(b.order)),
    );
  }
}

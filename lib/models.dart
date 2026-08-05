import 'package:uuid/uuid.dart';

const _uuid = Uuid();
String newId() => _uuid.v4();

/// A local student profile. No email required — matches a shared-device,
/// low-connectivity rural context (PRD section 4 & 5.1).
class StudentProfile {
  final String id;
  final String name;
  final String classCode;
  final String pinHash;
  final int avatarColorIndex;
  final DateTime createdAt;

  StudentProfile({
    required this.id,
    required this.name,
    required this.classCode,
    required this.pinHash,
    required this.avatarColorIndex,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'classCode': classCode,
        'pinHash': pinHash,
        'avatarColorIndex': avatarColorIndex,
        'createdAt': createdAt.toIso8601String(),
      };

  factory StudentProfile.fromJson(Map<String, dynamic> j) => StudentProfile(
        id: j['id'],
        name: j['name'],
        classCode: j['classCode'],
        pinHash: j['pinHash'],
        avatarColorIndex: j['avatarColorIndex'] ?? 0,
        createdAt: DateTime.parse(j['createdAt']),
      );
}

enum QuestionType { mcq, trueFalse, fillBlank }

class Question {
  final String id;
  final QuestionType type;
  final String text;
  final List<String> options; // empty for fillBlank
  final String correctAnswer;

  Question({
    required this.id,
    required this.type,
    required this.text,
    required this.options,
    required this.correctAnswer,
  });
}

class Quiz {
  final String id;
  final List<Question> questions;
  Quiz({required this.id, required this.questions});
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
    this.quiz,
  });
}

class LessonPack {
  final String id;
  final String subject;
  final String title;
  final int version;
  final double sizeMB;
  final List<Lesson> lessons;

  LessonPack({
    required this.id,
    required this.subject,
    required this.title,
    required this.version,
    required this.sizeMB,
    required this.lessons,
  });
}

enum ProgressType { lessonOpened, lessonCompleted, quizSubmitted }

/// Outbox-pattern sync event (PRD 7.3). Every meaningful student action
/// is appended here with a client-generated UUID so re-sending an
/// already-processed event is a safe no-op.
class ProgressEvent {
  final String id;
  final String studentId;
  final ProgressType type;
  final String lessonId;
  final String? quizId;
  final double? score;
  final DateTime createdAt;
  bool synced;

  ProgressEvent({
    required this.id,
    required this.studentId,
    required this.type,
    required this.lessonId,
    this.quizId,
    this.score,
    required this.createdAt,
    this.synced = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'studentId': studentId,
        'type': type.name,
        'lessonId': lessonId,
        'quizId': quizId,
        'score': score,
        'createdAt': createdAt.toIso8601String(),
        'synced': synced,
      };

  factory ProgressEvent.fromJson(Map<String, dynamic> j) => ProgressEvent(
        id: j['id'],
        studentId: j['studentId'],
        type: ProgressType.values.firstWhere((t) => t.name == j['type']),
        lessonId: j['lessonId'],
        quizId: j['quizId'],
        score: (j['score'] as num?)?.toDouble(),
        createdAt: DateTime.parse(j['createdAt']),
        synced: j['synced'] ?? false,
      );
}

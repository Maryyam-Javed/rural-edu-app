import 'package:hive/hive.dart';

enum ProgressEventType { lessonOpened, lessonCompleted, quizSubmitted }

String eventTypeToString(ProgressEventType t) {
  switch (t) {
    case ProgressEventType.lessonOpened:
      return 'lesson_opened';
    case ProgressEventType.lessonCompleted:
      return 'lesson_completed';
    case ProgressEventType.quizSubmitted:
      return 'quiz_submitted';
  }
}

ProgressEventType eventTypeFromString(String s) {
  switch (s) {
    case 'lesson_opened':
      return ProgressEventType.lessonOpened;
    case 'lesson_completed':
      return ProgressEventType.lessonCompleted;
    case 'quiz_submitted':
      return ProgressEventType.quizSubmitted;
    default:
      throw ArgumentError('Unknown event type: $s');
  }
}

/// A single queued action in the local "outbox" (PRD 7.3 Sync engine).
/// Every event has a client-generated UUID so re-sending it after a
/// dropped connection is a safe no-op on the backend (idempotent sync).
class ProgressEvent extends HiveObject {
  final String id; // UUID, generated on the device
  final String studentId;
  final ProgressEventType type;
  final Map<String, dynamic> payload; // lessonId, quizId, score, answers...
  final DateTime createdAt;
  bool synced;

  ProgressEvent({
    required this.id,
    required this.studentId,
    required this.type,
    required this.payload,
    required this.createdAt,
    this.synced = false,
  });
}

class ProgressEventAdapter extends TypeAdapter<ProgressEvent> {
  @override
  final int typeId = 1;

  @override
  ProgressEvent read(BinaryReader reader) {
    final map = reader.readMap();
    return ProgressEvent(
      id: map['id'] as String,
      studentId: map['studentId'] as String,
      type: eventTypeFromString(map['type'] as String),
      payload: Map<String, dynamic>.from(map['payload'] as Map),
      createdAt: DateTime.parse(map['createdAt'] as String),
      synced: map['synced'] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, ProgressEvent obj) {
    writer.writeMap({
      'id': obj.id,
      'studentId': obj.studentId,
      'type': eventTypeToString(obj.type),
      'payload': obj.payload,
      'createdAt': obj.createdAt.toIso8601String(),
      'synced': obj.synced,
    });
  }
}

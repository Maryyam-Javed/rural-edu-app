import 'package:hive_flutter/hive_flutter.dart';
import '../models/student.dart';
import '../models/progress_event.dart';

/// Every read in the app comes from local storage; every write goes to
/// local storage first, then gets queued for sync (PRD 7.1).
class LocalDbService {
  static const studentsBox = 'students';
  static const activeProfileBox = 'active_profile'; // single key: 'studentId'
  static const progressBox = 'progress'; // key: "studentId::lessonId"
  static const outboxBox = 'progress_events'; // ProgressEvent objects
  static const packsBox = 'downloaded_packs'; // key: packId, value: raw json
  static const packVersionsBox = 'pack_versions'; // key: packId, value: int

  static Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(StudentAdapter());
    Hive.registerAdapter(ProgressEventAdapter());

    await Hive.openBox<Student>(studentsBox);
    await Hive.openBox(activeProfileBox);
    await Hive.openBox(progressBox);
    await Hive.openBox<ProgressEvent>(outboxBox);
    await Hive.openBox(packsBox);
    await Hive.openBox(packVersionsBox);
  }

  // ---------- Profiles ----------

  static Box<Student> get _students => Hive.box<Student>(studentsBox);

  static List<Student> get allStudents => _students.values.toList();

  static Future<void> saveStudent(Student s) => _students.put(s.id, s);

  static Student? getStudent(String id) => _students.get(id);

  static Future<void> setActiveProfile(String studentId) =>
      Hive.box(activeProfileBox).put('studentId', studentId);

  static String? get activeProfileId =>
      Hive.box(activeProfileBox).get('studentId') as String?;

  static Student? get activeStudent {
    final id = activeProfileId;
    if (id == null) return null;
    return getStudent(id);
  }

  static Future<void> clearActiveProfile() =>
      Hive.box(activeProfileBox).delete('studentId');

  // ---------- Progress (per-lesson completion + quiz score) ----------

  static String _progressKey(String studentId, String lessonId) =>
      '$studentId::$lessonId';

  static Future<void> markLessonCompleted(
      String studentId, String lessonId) async {
    final box = Hive.box(progressBox);
    final key = _progressKey(studentId, lessonId);
    final existing = Map<String, dynamic>.from(
        (box.get(key) as Map?)?.cast<String, dynamic>() ?? {});
    existing['completed'] = true;
    await box.put(key, existing);
  }

  static Future<void> saveQuizScore(
      String studentId, String lessonId, double score) async {
    final box = Hive.box(progressBox);
    final key = _progressKey(studentId, lessonId);
    final existing = Map<String, dynamic>.from(
        (box.get(key) as Map?)?.cast<String, dynamic>() ?? {});
    existing['quizScore'] = score;
    existing['completed'] = true;
    await box.put(key, existing);
  }

  static Map<String, dynamic>? getProgress(String studentId, String lessonId) {
    final box = Hive.box(progressBox);
    final raw = box.get(_progressKey(studentId, lessonId));
    if (raw == null) return null;
    return Map<String, dynamic>.from((raw as Map).cast<String, dynamic>());
  }

  // ---------- Outbox (sync_events) ----------

  static Box<ProgressEvent> get _outbox => Hive.box<ProgressEvent>(outboxBox);

  static Future<void> enqueueEvent(ProgressEvent e) => _outbox.put(e.id, e);

  static List<ProgressEvent> get unsyncedEvents =>
      _outbox.values.where((e) => !e.synced).toList();

  static Future<void> markEventsSynced(List<String> ids) async {
    for (final id in ids) {
      final e = _outbox.get(id);
      if (e != null) {
        e.synced = true;
        await e.save();
      }
    }
  }

  // ---------- Downloaded packs ----------

  static Future<void> savePackJson(
      String packId, String rawJson, int version) async {
    await Hive.box(packsBox).put(packId, rawJson);
    await Hive.box(packVersionsBox).put(packId, version);
  }

  static List<String> get downloadedPackIds =>
      Hive.box(packsBox).keys.cast<String>().toList();

  static String? getPackJson(String packId) =>
      Hive.box(packsBox).get(packId) as String?;

  static int? getLocalPackVersion(String packId) =>
      Hive.box(packVersionsBox).get(packId) as int?;
}

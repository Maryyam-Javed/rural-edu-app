import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import '../models.dart';
import '../data/sample_content.dart';

/// Thin wrapper around Hive boxes. Everything is stored as JSON strings
/// so no generated type adapters are required — keeps the project
/// buildable with a plain `flutter pub get`.
class StorageService {
  StorageService._();
  static final StorageService instance = StorageService._();

  late Box _profilesBox;
  late Box _progressBox;
  late Box _downloadedBox;
  late Box _metaBox;

  Future<void> init() async {
    await Hive.initFlutter();
    _profilesBox = await Hive.openBox('profiles');
    _progressBox = await Hive.openBox('progress_events');
    _downloadedBox = await Hive.openBox('downloaded_packs');
    _metaBox = await Hive.openBox('meta');
  }

  // ---------- Profiles ----------
  List<StudentProfile> getProfiles() {
    return _profilesBox.values
        .map((v) => StudentProfile.fromJson(Map<String, dynamic>.from(jsonDecode(v))))
        .toList();
  }

  Future<void> saveProfile(StudentProfile p) async {
    await _profilesBox.put(p.id, jsonEncode(p.toJson()));
  }

  String? get activeProfileId => _metaBox.get('activeProfileId');

  Future<void> setActiveProfile(String id) async {
    await _metaBox.put('activeProfileId', id);
  }

  Future<void> clearActiveProfile() async {
    await _metaBox.delete('activeProfileId');
  }

  // ---------- Downloaded packs ----------
  bool isPackDownloaded(String packId) => _downloadedBox.containsKey(packId);

  List<String> get downloadedPackIds => _downloadedBox.keys.cast<String>().toList();

  Future<void> markPackDownloaded(String packId) async {
    await _downloadedBox.put(packId, true);
  }

  LessonPack? getPack(String packId) {
    try {
      return availableLessonPacks.firstWhere((p) => p.id == packId);
    } catch (_) {
      return null;
    }
  }

  // ---------- Per-student lesson state ----------
  String _lessonKey(String studentId, String lessonId) => 'lesson_${studentId}_$lessonId';

  bool isLessonCompleted(String studentId, String lessonId) =>
      _metaBox.get(_lessonKey(studentId, lessonId), defaultValue: false);

  Future<void> markLessonCompleted(String studentId, String lessonId) async {
    await _metaBox.put(_lessonKey(studentId, lessonId), true);
  }

  String _quizScoreKey(String studentId, String quizId) => 'quizscore_${studentId}_$quizId';

  double? getQuizScore(String studentId, String quizId) =>
      _metaBox.get(_quizScoreKey(studentId, quizId));

  Future<void> saveQuizScore(String studentId, String quizId, double score) async {
    await _metaBox.put(_quizScoreKey(studentId, quizId), score);
  }

  // ---------- Progress outbox ----------
  Future<void> addProgressEvent(ProgressEvent e) async {
    await _progressBox.put(e.id, jsonEncode(e.toJson()));
  }

  List<ProgressEvent> unsyncedEvents(String studentId) {
    return _progressBox.values
        .map((v) => ProgressEvent.fromJson(Map<String, dynamic>.from(jsonDecode(v))))
        .where((e) => e.studentId == studentId && !e.synced)
        .toList();
  }

  List<ProgressEvent> allEventsForStudent(String studentId) {
    return _progressBox.values
        .map((v) => ProgressEvent.fromJson(Map<String, dynamic>.from(jsonDecode(v))))
        .where((e) => e.studentId == studentId)
        .toList();
  }

  Future<void> markEventSynced(String eventId) async {
    final raw = _progressBox.get(eventId);
    if (raw == null) return;
    final e = ProgressEvent.fromJson(Map<String, dynamic>.from(jsonDecode(raw)));
    e.synced = true;
    await _progressBox.put(eventId, jsonEncode(e.toJson()));
  }

  DateTime? get lastSyncTime {
    final iso = _metaBox.get('lastSync');
    return iso == null ? null : DateTime.parse(iso);
  }

  Future<void> setLastSyncTime(DateTime t) async {
    await _metaBox.put('lastSync', t.toIso8601String());
  }
}

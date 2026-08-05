import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;
import '../models/lesson_pack.dart';
import 'local_db_service.dart';

/// Handles "downloading" lesson packs (PRD 5.1, 7.2, 7.3).
///
/// For the fellowship demo, if the backend isn't reachable, this falls
/// back to a bundled sample pack asset — so the app is usable and the
/// offline flow can be demoed even before the backend is wired up.
class ContentService {
  /// Change this to your backend URL.
  /// - Android emulator -> host machine: http://10.0.2.2:3000
  /// - iOS simulator -> host machine:   http://localhost:3000
  /// - Physical device on same Wi-Fi:   http://<your-computer-LAN-IP>:3000
  static const String backendBaseUrl = 'http://10.0.2.2:3000';

  /// Returns manifest entries: [{id, subject, title, version, sizeBytes}]
  /// Falls back to the single bundled sample pack if the backend can't
  /// be reached (this IS the offline-first behavior in action).
  static Future<List<Map<String, dynamic>>> fetchAvailablePacks() async {
    try {
      final res = await http
          .get(Uri.parse('$backendBaseUrl/content/manifest'))
          .timeout(const Duration(seconds: 4));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as List;
        return data.cast<Map<String, dynamic>>();
      }
    } catch (_) {
      // No connectivity / backend down — fall back to bundled sample.
    }
    final bundled = await _loadBundledSampleRaw();
    final j = jsonDecode(bundled);
    return [
      {
        'id': j['id'],
        'subject': j['subject'],
        'title': j['title'],
        'version': j['version'],
        'sizeBytes': utf8.encode(bundled).length,
      }
    ];
  }

  static Future<String> _loadBundledSampleRaw() =>
      rootBundle.loadString('assets/sample_pack.json');

  /// Downloads (or falls back to bundled) a full pack and stores it
  /// atomically as local JSON — mirrors "the whole pack unpacks or the
  /// download is retried" from PRD 7.2.
  static Future<LessonPack> downloadPack(String packId, int version) async {
    String raw;
    try {
      final res = await http
          .get(Uri.parse('$backendBaseUrl/content/pack/$packId'))
          .timeout(const Duration(seconds: 8));
      if (res.statusCode != 200) throw Exception('bad status');
      raw = res.body;
    } catch (_) {
      raw = await _loadBundledSampleRaw();
    }

    final json = jsonDecode(raw);
    // Only commit to local storage once the whole payload has parsed
    // successfully -> atomic "all or nothing" unpack.
    await LocalDbService.savePackJson(packId, raw, version);
    return LessonPack.fromJson(json);
  }

  static LessonPack? loadDownloadedPack(String packId) {
    final raw = LocalDbService.getPackJson(packId);
    if (raw == null) return null;
    return LessonPack.fromJson(jsonDecode(raw));
  }

  static List<LessonPack> loadAllDownloadedPacks() {
    return LocalDbService.downloadedPackIds
        .map((id) => loadDownloadedPack(id))
        .whereType<LessonPack>()
        .toList();
  }

  /// Checks the backend manifest for a newer version of an already
  /// downloaded pack (PRD 7.3 pull sync).
  static Future<bool> hasUpdate(String packId) async {
    final localVersion = LocalDbService.getLocalPackVersion(packId);
    if (localVersion == null) return false;
    try {
      final packs = await fetchAvailablePacks();
      final match = packs.firstWhere((p) => p['id'] == packId,
          orElse: () => {});
      if (match.isEmpty) return false;
      return (match['version'] as int) > localVersion;
    } catch (_) {
      return false;
    }
  }
}

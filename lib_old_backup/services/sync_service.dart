import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/progress_event.dart';
import 'content_service.dart';
import 'local_db_service.dart';

enum SyncState { idle, syncing, success, error, offline }

/// Implements PRD 5.3 / 7.3: silent background+foreground push of the
/// outbox, resumable and idempotent by event UUID, plus a manual
/// "Sync now" fallback.
class SyncService {
  static Future<SyncState> syncNow() async {
    final pending = LocalDbService.unsyncedEvents;
    if (pending.isEmpty) return SyncState.success;

    try {
      // Batch push. Backend acks by event id; only those get marked
      // synced locally, so a dropped connection mid-sync just resumes
      // from the remaining unsynced items next time (PRD 5.3 step 5).
      final body = jsonEncode({
        'events': pending
            .map((e) => {
                  'id': e.id,
                  'studentId': e.studentId,
                  'type': eventTypeToString(e.type),
                  'payload': e.payload,
                  'createdAt': e.createdAt.toIso8601String(),
                })
            .toList(),
      });

      final res = await http
          .post(
            Uri.parse('${ContentService.backendBaseUrl}/sync/events'),
            headers: {'Content-Type': 'application/json'},
            body: body,
          )
          .timeout(const Duration(seconds: 6));

      if (res.statusCode != 200) return SyncState.error;

      final data = jsonDecode(res.body);
      final ackedIds = (data['ackedIds'] as List).cast<String>();
      await LocalDbService.markEventsSynced(ackedIds);

      return SyncState.success;
    } catch (_) {
      return SyncState.offline;
    }
  }

  static int get pendingCount => LocalDbService.unsyncedEvents.length;
}

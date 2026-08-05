import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'storage_service.dart';

enum SyncState { offline, syncing, upToDate }

/// Simulates the backend push described in PRD 7.3. There is no real
/// server in this fellowship build, so a "sync" here means: check
/// connectivity, then mark queued events as synced after a short
/// realistic delay, exactly like a batched POST /sync/events call would.
class SyncService {
  SyncService._();
  static final SyncService instance = SyncService._();

  final _stateController = StreamController<SyncState>.broadcast();
  Stream<SyncState> get stateStream => _stateController.stream;
  SyncState _lastState = SyncState.offline;
  SyncState get lastState => _lastState;

  StreamSubscription? _connSub;

  void start(String studentId) {
    _connSub?.cancel();
    _connSub = Connectivity().onConnectivityChanged.listen((result) {
      final online = result != ConnectivityResult.none;
      if (online) {
        syncNow(studentId);
      } else {
        _emit(SyncState.offline);
      }
    });
    checkAndSync(studentId);
  }

  Future<void> checkAndSync(String studentId) async {
    final result = await Connectivity().checkConnectivity();
    final online = result != ConnectivityResult.none;
    if (online) {
      await syncNow(studentId);
    } else {
      _emit(SyncState.offline);
    }
  }

  Future<void> syncNow(String studentId) async {
    final pending = StorageService.instance.unsyncedEvents(studentId);
    if (pending.isEmpty) {
      _emit(SyncState.upToDate);
      return;
    }
    _emit(SyncState.syncing);
    // Simulate batched network round-trip. Each event is idempotent by
    // UUID, so resuming after a drop mid-sync is always safe.
    for (final e in pending) {
      await Future.delayed(const Duration(milliseconds: 250));
      await StorageService.instance.markEventSynced(e.id);
    }
    await StorageService.instance.setLastSyncTime(DateTime.now());
    _emit(SyncState.upToDate);
  }

  void _emit(SyncState s) {
    _lastState = s;
    _stateController.add(s);
  }

  void dispose() {
    _connSub?.cancel();
    _stateController.close();
  }
}

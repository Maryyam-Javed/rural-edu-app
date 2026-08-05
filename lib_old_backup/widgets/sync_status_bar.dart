import 'package:flutter/material.dart';
import '../services/connectivity_service.dart';
import '../services/sync_service.dart';

/// PRD 5.3 step 4: "a subtle non-blocking sync indicator ... never a
/// blocking modal", plus the P0 manual "Sync now" fallback button.
class SyncStatusBar extends StatefulWidget {
  final ConnectivityService connectivity;
  const SyncStatusBar({super.key, required this.connectivity});

  @override
  State<SyncStatusBar> createState() => _SyncStatusBarState();
}

class _SyncStatusBarState extends State<SyncStatusBar> {
  bool _online = false;
  bool _syncing = false;
  DateTime? _lastSynced;

  @override
  void initState() {
    super.initState();
    _online = widget.connectivity.isOnline;
    widget.connectivity.onStatusChange.listen((online) {
      if (!mounted) return;
      setState(() => _online = online);
      if (online) _runSync();
    });
    if (_online) _runSync();
  }

  Future<void> _runSync() async {
    if (_syncing) return;
    setState(() => _syncing = true);
    final result = await SyncService.syncNow();
    if (!mounted) return;
    setState(() {
      _syncing = false;
      if (result == SyncState.success) _lastSynced = DateTime.now();
    });
  }

  @override
  Widget build(BuildContext context) {
    final pending = SyncService.pendingCount;
    final color = _online ? Colors.green : Colors.grey;
    final label = _syncing
        ? 'Syncing…'
        : _online
            ? (pending > 0 ? '$pending pending' : 'Up to date')
            : 'Offline';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      color: Colors.black.withOpacity(0.03),
      child: Row(
        children: [
          Icon(_online ? Icons.cloud_done : Icons.cloud_off,
              size: 16, color: color),
          const SizedBox(width: 6),
          Text(label, style: TextStyle(fontSize: 12, color: color)),
          const Spacer(),
          if (_lastSynced != null)
            Text(
              'Last sync: ${_lastSynced!.hour.toString().padLeft(2, '0')}:${_lastSynced!.minute.toString().padLeft(2, '0')}',
              style: const TextStyle(fontSize: 11, color: Colors.grey),
            ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: _syncing ? null : _runSync,
            child: const Text('Sync now', style: TextStyle(fontSize: 12)),
          ),
        ],
      ),
    );
  }
}

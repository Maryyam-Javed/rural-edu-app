import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';

/// Wraps connectivity_plus so the rest of the app only cares about
/// "online" vs "offline" (PRD 5.3 step 1, 6: "Connectivity-aware UI").
class ConnectivityService {
  static final ConnectivityService instance = ConnectivityService._();
  ConnectivityService._();

  final _controller = StreamController<bool>.broadcast();
  StreamSubscription? _sub;
  bool _isOnline = false;

  bool get isOnline => _isOnline;
  Stream<bool> get onStatusChange => _controller.stream;

  Future<void> start() async {
    final initial = await Connectivity().checkConnectivity();
    _isOnline = _resultIsOnline(initial);
    _controller.add(_isOnline);

    _sub = Connectivity().onConnectivityChanged.listen((result) {
      final online = _resultIsOnline(result);
      if (online != _isOnline) {
        _isOnline = online;
        _controller.add(_isOnline);
      }
    });
  }

  bool _resultIsOnline(dynamic result) {
    // connectivity_plus >=5 returns a List<ConnectivityResult>; handle both
    // list and single-value shapes defensively.
    if (result is List<ConnectivityResult>) {
      return result.any((r) => r != ConnectivityResult.none);
    }
    if (result is ConnectivityResult) {
      return result != ConnectivityResult.none;
    }
    return false;
  }

  void dispose() {
    _sub?.cancel();
    _controller.close();
  }
}

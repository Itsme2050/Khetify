import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';

/// Result from a connectivity check with more context than raw [ConnectivityResult].
enum ConnectionStatus {
  online,
  offline,
}

/// Stream-based connectivity monitor.
///
/// - Emits [ConnectionStatus.online] or [ConnectionStatus.offline] whenever the
///   network state changes.
/// - Tracks the last known status so consumers can poll without awaiting an
///   async check every time.
/// - Exposes a [checkNow] future for one-shot checks.
class ConnectivityService {
  final Connectivity _connectivity = Connectivity();
  StreamSubscription<List<ConnectivityResult>>? _subscription;

  /// The **single controller** behind which all consumers listen.
  final StreamController<ConnectionStatus> _controller =
      StreamController<ConnectionStatus>.broadcast();

  /// Latest known status — updated on every connectivity change and on start.
  ConnectionStatus _lastStatus = ConnectionStatus.online;
  ConnectionStatus get lastStatus => _lastStatus;

  /// Public stream for Riverpod / UI watchers.
  Stream<ConnectionStatus> get stream => _controller.stream;

  // ---------------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------------

  /// Start listening to platform connectivity changes.
  ///
  /// Call once from `main()` or a top-level provider initializer.
  Future<void> start() async {
    // Read current state first so [_lastStatus] is accurate on day one.
    _lastStatus = await _checkNow();

    // Fire an initial value so late subscribers still get a status.
    _controller.add(_lastStatus);

    // Subscribe to platform changes.
    await _subscription?.cancel();
    _subscription = _connectivity.onConnectivityChanged.listen(_onChange);
  }

  /// Stop listening.  Call from a lifecycle-aware widget when the app
  /// backgrounds or when you no longer need connectivity updates.
  Future<void> stop() async {
    await _subscription?.cancel();
    _subscription = null;
  }

  /// Dispose the underlying stream controller (typically never needed because
  /// the service lives for the entire app lifetime).
  void dispose() {
    _subscription?.cancel();
    _controller.close();
  }

  // ---------------------------------------------------------------------------
  // One-shot check
  // ---------------------------------------------------------------------------

  /// Do a single connectivity check *right now* and return the status.
  Future<ConnectionStatus> checkNow() => _checkNow();

  Future<ConnectionStatus> _checkNow() async {
    final result = await _connectivity.checkConnectivity();
    return _mapResult(result);
  }

  // ---------------------------------------------------------------------------
  // Internals
  // ---------------------------------------------------------------------------

  void _onChange(List<ConnectivityResult> results) {
    final status = _mapResult(results);
    if (status != _lastStatus) {
      _lastStatus = status;
      _controller.add(status);
    }
  }

  ConnectionStatus _mapResult(List<ConnectivityResult> results) {
    return results.contains(ConnectivityResult.none)
        ? ConnectionStatus.offline
        : ConnectionStatus.online;
  }
}

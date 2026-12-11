import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:khetify/core/constants/app_constants.dart';
import 'package:khetify/core/services/connectivity_service.dart';
import 'package:khetify/core/services/storage.dart';
import 'package:khetify/data/models/pending_operation.dart';
import 'package:khetify/data/models/sync_history_entry.dart';

/// Callback signature invoked after each pending operation is processed.
typedef SyncProgressCallback = void Function(int processed, int total, bool success);

/// Manages a FIFO queue of [PendingOperation]s stored in Hive.
///
/// Listens to [ConnectivityService] and automatically replays all queued
/// operations as soon as the device transitions from offline → online.
class SyncManager {
  final ConnectivityService _connectivity;
  StreamSubscription<ConnectionStatus>? _subscription;

  /// The in-memory queue snapshot.  Always kept in sync with Hive.
  List<PendingOperation> _queue = [];

  /// Timestamp of the most recent successful sync (or null if never synced).
  DateTime? _lastSyncedAt;

  /// Public getter so the UI can display "Last synced … ago".
  DateTime? get lastSyncedAt => _lastSyncedAt;

  /// Most recent sync history entries (newest first, max 5).
  List<SyncHistoryEntry> _history = [];

  /// Public getter for the sync-history dropdown.
  List<SyncHistoryEntry> get syncHistory => List.unmodifiable(_history);

  /// Create a [SyncManager] and optionally start listening for reconnection.
  SyncManager({required ConnectivityService connectivityService})
      : _connectivity = connectivityService {
    _loadQueue();
    _loadLastSyncTimestamp();
    _loadHistory();
    _startListening();
  }

  // ---------------------------------------------------------------------------
  // Public API
  // ---------------------------------------------------------------------------

  /// Number of pending (unsynced) operations.
  int get pendingCount => _queue.length;

  /// The current queue (read-only).
  List<PendingOperation> get pendingOperations => List.unmodifiable(_queue);

  /// Enqueue a new operation.  It will be persisted immediately and replayed
  /// when the device reconnects.
  void queueOperation(PendingOperation operation) {
    _queue.add(operation);
    _persistQueue();
    debugPrint('[SyncManager] Queued ${operation.type.name} (${operation.id}) — total pending: $pendingCount');
  }

  /// Remove all pending operations (e.g. user chose "clear queue").
  void clearQueue() {
    _queue.clear();
    _persistQueue();
    debugPrint('[SyncManager] Queue cleared');
  }

  /// Force an immediate sync attempt regardless of current connectivity.
  /// Returns the number of successfully processed operations.
  Future<int> syncNow({SyncProgressCallback? onProgress}) async {
    final count = await _processQueue(onProgress: onProgress);
    return count;
  }

  /// Call when the app starts to replay operations that may have been queued
  /// while the app was closed.
  Future<void> processPendingOnStart() async {
    if (_queue.isEmpty) return;
    debugPrint('[SyncManager] Processing ${_queue.length} pending operation(s) from previous session');
    await _processQueue();
  }

  // ---------------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------------

  /// Stop listening to connectivity changes.
  void dispose() {
    _subscription?.cancel();
    _subscription = null;
  }

  // ---------------------------------------------------------------------------
  // Internals
  // ---------------------------------------------------------------------------

  void _startListening() {
    _subscription = _connectivity.stream.listen((status) {
      if (status == ConnectionStatus.online && _queue.isNotEmpty) {
        debugPrint('[SyncManager] Back online — processing ${_queue.length} pending operation(s)');
        _processQueue();
      }
    });
  }

  /// Replay every item in the queue in FIFO order.
  ///
  /// Stops at the first failure to avoid cascading errors.
  Future<int> _processQueue({SyncProgressCallback? onProgress}) async {
    if (_queue.isEmpty) return 0;

    final snapshot = List<PendingOperation>.from(_queue);
    int processed = 0;

    for (final op in snapshot) {
      try {
        await _executeOperation(op);
        _queue.remove(op);
        processed++;
        onProgress?.call(processed, snapshot.length, true);
        _addHistoryEntry(op.type, true);
        debugPrint('[SyncManager] ✅ ${op.type.name} succeeded');
      } catch (e) {
        debugPrint('[SyncManager] ❌ ${op.type.name} failed: $e');
        onProgress?.call(processed, snapshot.length, false);
        _addHistoryEntry(op.type, false);
        // Leave the failed op in the queue for retry.
        break;
      }
    }

    _persistQueue();
    if (processed > 0) {
      _lastSyncedAt = DateTime.now();
      _persistLastSyncTimestamp();
    }
    return processed;
  }

  /// Actually run a single queued operation.
  ///
  /// In the current implementation chat messages are simply re-persisted to
  /// Hive (no server round-trip).  When real API endpoints exist for each
  /// operation type, add the HTTP/Dio call here.
  Future<void> _executeOperation(PendingOperation op) async {
    switch (op.type) {
      case OperationType.chatMessage:
        // The chat repo already persists to Hive; this is a no-op for now
        // because messages are saved immediately.  In the future this could
        // POST to a server.
        await Future.value();
        break;

      case OperationType.weatherRefresh:
        // Weather data is cached; the next fetch will pull fresh data.
        await Future.value();
        break;

      case OperationType.scanResult:
        // Scan results are already persisted locally.
        await Future.value();
        break;

      case OperationType.calendarSync:
        // Calendar tasks are fully local; no server to sync to yet.
        await Future.value();
        break;
    }
  }

  // ---------------------------------------------------------------------------
  // History helpers
  // ---------------------------------------------------------------------------

  /// Keep at most 5 entries, newest first.
  void _addHistoryEntry(OperationType type, bool success) {
    _history.insert(
      0,
      SyncHistoryEntry(
        id: '${DateTime.now().millisecondsSinceEpoch}',
        type: type,
        timestamp: DateTime.now(),
        success: success,
      ),
    );
    if (_history.length > 5) {
      _history = _history.sublist(0, 5);
    }
    _persistHistory();
  }

  void _loadHistory() {
    try {
      final raw = (Storage.get<List<dynamic>>(
        AppConstants.cropsBox, 'sync_history',
        defaultValue: <String>[],
      ) ?? <String>[]).cast<String>();
      _history = raw
          .map((json) =>
              SyncHistoryEntry.fromJson(jsonDecode(json) as Map<String, dynamic>))
          .toList();
    } catch (_) {
      _history = [];
    }
  }

  void _persistHistory() {
    final raw = _history.map((e) => jsonEncode(e.toJson())).toList();
    Storage.set(AppConstants.cropsBox, 'sync_history', raw);
  }

  // ---------------------------------------------------------------------------
  // Persistence helpers (Hive)
  // ---------------------------------------------------------------------------

  void _loadLastSyncTimestamp() {
    final raw = Storage.get<int>(AppConstants.cropsBox, 'last_synced_at');
    if (raw != null) {
      _lastSyncedAt = DateTime.fromMillisecondsSinceEpoch(raw);
    }
  }

  void _persistLastSyncTimestamp() {
    Storage.set(AppConstants.cropsBox, 'last_synced_at', _lastSyncedAt?.millisecondsSinceEpoch);
  }

  void _loadQueue() {
    try {
      final raw = (Storage.get<List<dynamic>>(
        AppConstants.cropsBox, 'pending_sync_queue',
        defaultValue: <String>[],
      ) ?? <String>[]).cast<String>();
      _queue = raw
          .map((json) => PendingOperation.fromJson(jsonDecode(json) as Map<String, dynamic>))
          .toList(growable: true);
    } catch (_) {
      _queue = [];
    }
  }

  void _persistQueue() {
    final raw = _queue.map((op) => jsonEncode(op.toJson())).toList();
    Storage.set(AppConstants.cropsBox, 'pending_sync_queue', raw);
  }
}

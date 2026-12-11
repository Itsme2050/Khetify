import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:khetify/core/services/web_storage.dart';
import 'package:khetify/core/services/connectivity_service.dart';
import 'package:khetify/data/models/pending_operation.dart';
import 'package:khetify/data/models/sync_history_entry.dart';

/// Web-compatible [SyncManager] that stores its queue in memory (no Hive).
///
/// Sync history and timestamps are kept in [WebStorage] so they survive a
/// page refresh.
typedef SyncProgressCallback = void Function(int processed, int total, bool success);

class WebSyncManager {
  final ConnectivityService _connectivity;
  StreamSubscription<ConnectionStatus>? _subscription;

  List<PendingOperation> _queue = [];
  DateTime? _lastSyncedAt;
  List<SyncHistoryEntry> _history = [];

  DateTime? get lastSyncedAt => _lastSyncedAt;
  int get pendingCount => _queue.length;
  List<PendingOperation> get pendingOperations => List.unmodifiable(_queue);
  List<SyncHistoryEntry> get syncHistory => List.unmodifiable(_history);

  WebSyncManager({required ConnectivityService connectivityService})
      : _connectivity = connectivityService {
    _loadFromMemory();
    _startListening();
  }

  void queueOperation(PendingOperation operation) {
    _queue.add(operation);
    _persistQueue();
    debugPrint('[WebSyncManager] Queued ${operation.type.name} — total pending: $pendingCount');
  }

  void clearQueue() {
    _queue.clear();
    _persistQueue();
  }

  Future<int> syncNow({SyncProgressCallback? onProgress}) async {
    return _processQueue(onProgress: onProgress);
  }

  Future<void> processPendingOnStart() async {
    if (_queue.isEmpty) return;
    debugPrint('[WebSyncManager] Processing ${_queue.length} pending operation(s)');
    await _processQueue();
  }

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
        _processQueue();
      }
    });
  }

  Future<int> _processQueue({SyncProgressCallback? onProgress}) async {
    if (_queue.isEmpty) return 0;
    final snapshot = List<PendingOperation>.from(_queue);
    int processed = 0;

    for (final op in snapshot) {
      try {
        await Future.value(); // no-op (same as native SyncManager)
        _queue.remove(op);
        processed++;
        onProgress?.call(processed, snapshot.length, true);
        _addHistoryEntry(op.type, true);
      } catch (e) {
        onProgress?.call(processed, snapshot.length, false);
        _addHistoryEntry(op.type, false);
        break;
      }
    }
    _persistQueue();
    if (processed > 0) {
      _lastSyncedAt = DateTime.now();
      _persistTimestamp();
    }
    return processed;
  }

  void _addHistoryEntry(OperationType type, bool success) {
    _history.insert(0, SyncHistoryEntry(
      id: '${DateTime.now().millisecondsSinceEpoch}',
      type: type,
      timestamp: DateTime.now(),
      success: success,
    ));
    if (_history.length > 5) _history = _history.sublist(0, 5);
    _persistHistory();
  }

  // ---------------------------------------------------------------------------
  // Persistence via WebStorage (in-memory with localStorage fallback)
  // ---------------------------------------------------------------------------

  void _loadFromMemory() {
    try {
      final box = WebStorage.box('crops');
      final raw = (box['pending_sync_queue'] as List<dynamic>?)?.cast<String>() ?? <String>[];
      _queue = raw
          .map((s) => PendingOperation.fromJson(jsonDecode(s) as Map<String, dynamic>))
          .toList();

      final ts = box['last_synced_at'] as int?;
      if (ts != null) _lastSyncedAt = DateTime.fromMillisecondsSinceEpoch(ts);

      final hist = (box['sync_history'] as List<dynamic>?)?.cast<String>() ?? <String>[];
      _history = hist
          .map((s) => SyncHistoryEntry.fromJson(jsonDecode(s) as Map<String, dynamic>))
          .toList();
    } catch (_) {
      _queue = [];
      _history = [];
    }
  }

  void _persistQueue() {
    final raw = _queue.map((op) => jsonEncode(op.toJson())).toList();
    WebStorage.set('crops', 'pending_sync_queue', raw);
  }

  void _persistTimestamp() {
    WebStorage.set('crops', 'last_synced_at', _lastSyncedAt?.millisecondsSinceEpoch);
  }

  void _persistHistory() {
    final raw = _history.map((e) => jsonEncode(e.toJson())).toList();
    WebStorage.set('crops', 'sync_history', raw);
  }
}

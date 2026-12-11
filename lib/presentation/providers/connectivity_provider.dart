import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khetify/core/services/connectivity_service.dart';
import 'package:khetify/core/services/sync_manager.dart';

/// Singleton instance kept alive for the app's lifetime.
final connectivityServiceProvider = Provider<ConnectivityService>((ref) {
  final service = ConnectivityService();
  ref.onDispose(() => service.dispose());
  return service;
});

/// Stream provider that emits [ConnectionStatus] changes.
///
/// Widgets can watch this to react to online/offline transitions.
final connectivityProvider = StreamProvider<ConnectionStatus>((ref) {
  final service = ref.watch(connectivityServiceProvider);
  return service.stream;
});

/// Provider for the singleton [SyncManager].
final syncManagerProvider = Provider<SyncManager>((ref) {
  final service = ref.watch(connectivityServiceProvider);
  return SyncManager(connectivityService: service);
});

/// Derived boolean provider — true when the device is offline.
final isOfflineProvider = Provider<bool>((ref) {
  return ref.watch(connectivityProvider).asData?.value == ConnectionStatus.offline;
});

/// The number of pending operations waiting to be synced.
final pendingSyncCountProvider = Provider<int>((ref) {
  final mgr = ref.watch(syncManagerProvider);
  return mgr.pendingCount;
});

/// The last sync attempt result — null if never synced, true if last sync
/// succeeded, false if it failed.
final lastSyncResultProvider = Provider<bool?>((ref) => null);

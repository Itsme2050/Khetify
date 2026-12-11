import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khetify/data/repositories/scan_repository.dart';
import 'package:khetify/domain/models/scan_model.dart';

/// Scan state machine
enum ScanState {
  idle,
  cameraReady,
  scanning,
  processing,
  completed,
  error,
}

class ScanNotifier extends StateNotifier<ScanState> {
  final ScanRepository _repository;

  ScanNotifier()
      : _repository = ScanRepository(),
        super(ScanState.idle) {
    loadScanHistory();
  }

  List<ScanResultModel> _scanHistory = [];

  List<ScanResultModel> get scanHistory => _scanHistory;

  ScanResultModel? _lastResult;
  ScanResultModel? get lastResult => _lastResult;

  /// Start the scanning animation
  void startScanning() {
    state = ScanState.scanning;
  }

  /// Process a captured image through AI detection
  Future<void> processImage(String imagePath) async {
    state = ScanState.processing;

    try {
      // Simulate AI processing delay (in production, this would call TFLite)
      await Future.delayed(const Duration(seconds: 3));

      // For demo, return a sample result
      _lastResult = ScanResultModel.lateBlight;
      _scanHistory.insert(0, _lastResult!);

      // Persist to Hive
      _repository.saveScan(_lastResult!);

      state = ScanState.completed;
    } catch (e) {
      state = ScanState.error;
    }
  }

  /// Reset scan state
  void resetScan() {
    _lastResult = null;
    state = ScanState.idle;
  }

  /// Load scan history from persistent storage
  void loadScanHistory() {
    _scanHistory = _repository.loadHistory();
  }

  /// Delete a single scan from history
  void deleteScan(String id) {
    _scanHistory.removeWhere((s) => s.id == id);
    _repository.deleteScan(id);
  }

  /// Clear all scan history
  void clearHistory() {
    _scanHistory = [];
    _repository.clearHistory();
  }
}

final scanProvider = StateNotifierProvider<ScanNotifier, ScanState>(
  (ref) => ScanNotifier(),
);

final scanHistoryProvider = Provider<List<ScanResultModel>>((ref) {
  return ref.watch(scanProvider.notifier).scanHistory;
});

final lastScanResultProvider = Provider<ScanResultModel?>((ref) {
  return ref.watch(scanProvider.notifier).lastResult;
});

import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khetify/core/constants/app_constants.dart';
import 'package:khetify/core/services/storage.dart';
import 'package:khetify/domain/models/scan_model.dart';

/// Repository for plant scan results with Hive persistence
class ScanRepository {
  static const int _maxHistoryItems = 50;

  /// Load scan history from Storage
  List<ScanResultModel> loadHistory() {
    try {
      final historyJson = (Storage.get<List<dynamic>>(
        AppConstants.scansBox, 'history',
        defaultValue: <String>[],
      ) ?? <String>[]).cast<String>();

      if (historyJson.isEmpty) {
        return [];
      }

      return historyJson
          .map((json) => _deserializeScan(json))
          .where((s) => s != null)
          .cast<ScanResultModel>()
          .toList();
    } catch (e) {
      return [];
    }
  }

  /// Save a scan result to history
  void saveScan(ScanResultModel scan) {
    try {
      final historyJson = (Storage.get<List<dynamic>>(
        AppConstants.scansBox, 'history',
        defaultValue: <String>[],
      ) ?? <String>[]).cast<String>();

      historyJson.insert(0, _serializeScan(scan));

      if (historyJson.length > _maxHistoryItems) {
        historyJson.removeRange(_maxHistoryItems, historyJson.length);
      }

      Storage.set(AppConstants.scansBox, 'history', historyJson);
    } catch (_) {}
  }

  /// Delete a single scan from history
  void deleteScan(String id) {
    try {
      final historyJson = (Storage.get<List<dynamic>>(
        AppConstants.scansBox, 'history',
        defaultValue: <String>[],
      ) ?? <String>[]).cast<String>();

      historyJson.removeWhere((json) {
        final map = jsonDecode(json) as Map<String, dynamic>;
        return map['id'] == id;
      });

      Storage.set(AppConstants.scansBox, 'history', historyJson);
    } catch (_) {}
  }

  /// Clear all scan history
  void clearHistory() {
    Storage.delete(AppConstants.scansBox, 'history');
  }

  /// Serialize ScanResultModel to JSON string
  String _serializeScan(ScanResultModel scan) {
    final map = {
      'id': scan.id,
      'plantName': scan.plantName,
      'plantHindiName': scan.plantHindiName,
      'diseaseName': scan.diseaseName,
      'diseaseHindiName': scan.diseaseHindiName,
      'confidenceScore': scan.confidenceScore,
      'description': scan.description,
      'symptoms': scan.symptoms,
      'causes': scan.causes,
      'treatment': scan.treatment,
      'organicTreatment': scan.organicTreatment,
      'prevention': scan.prevention,
      'severity': scan.severity.index,
      'timestamp': scan.timestamp.millisecondsSinceEpoch,
      'isHealthy': scan.isHealthy,
    };
    return jsonEncode(map);
  }

  /// Deserialize JSON string to ScanResultModel
  ScanResultModel? _deserializeScan(String json) {
    try {
      final map = jsonDecode(json) as Map<String, dynamic>;
      return ScanResultModel(
        id: map['id'] as String,
        plantName: map['plantName'] as String,
        plantHindiName: map['plantHindiName'] as String? ?? '',
        diseaseName: map['diseaseName'] as String,
        diseaseHindiName: map['diseaseHindiName'] as String? ?? '',
        confidenceScore: (map['confidenceScore'] as num).toDouble(),
        description: map['description'] as String,
        symptoms: map['symptoms'] as String,
        causes: map['causes'] as String? ?? '',
        treatment: map['treatment'] as String,
        organicTreatment: map['organicTreatment'] as String? ?? '',
        prevention: map['prevention'] as String,
        severity: DiseaseSeverity.values[map['severity'] as int? ?? 0],
        timestamp:
            DateTime.fromMillisecondsSinceEpoch(map['timestamp'] as int),
        imagePath: map['imagePath'] as String?,
        isHealthy: map['isHealthy'] as bool? ?? false,
      );
    } catch (_) {
      return null;
    }
  }
}

/// Riverpod provider for ScanRepository
final scanRepositoryProvider = Provider<ScanRepository>((ref) {
  return ScanRepository();
});

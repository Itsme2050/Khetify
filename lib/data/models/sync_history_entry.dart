import 'package:khetify/data/models/pending_operation.dart';

/// A single completed (or failed) sync operation shown in the sync-history
/// dropdown.
class SyncHistoryEntry {
  final String id;
  final OperationType type;
  final DateTime timestamp;
  final bool success;

  const SyncHistoryEntry({
    required this.id,
    required this.type,
    required this.timestamp,
    required this.success,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.index,
        'timestamp': timestamp.millisecondsSinceEpoch,
        'success': success,
      };

  factory SyncHistoryEntry.fromJson(Map<String, dynamic> json) {
    return SyncHistoryEntry(
      id: json['id'] as String,
      type: OperationType.values[json['type'] as int],
      timestamp:
          DateTime.fromMillisecondsSinceEpoch(json['timestamp'] as int),
      success: json['success'] as bool,
    );
  }
}

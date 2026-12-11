/// Types of operations that can be queued for offline sync.
enum OperationType {
  chatMessage,
  weatherRefresh,
  scanResult,
  calendarSync,
}

/// A single pending operation stored in Hive while offline.
///
/// When the device comes back online, the [SyncManager] replays these
/// operations in FIFO order.
class PendingOperation {
  final String id;
  final OperationType type;
  final DateTime createdAt;
  final Map<String, dynamic> payload;

  const PendingOperation({
    required this.id,
    required this.type,
    required this.createdAt,
    required this.payload,
  });

  /// Serialise to a JSON-encodable map.
  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.index,
        'createdAt': createdAt.millisecondsSinceEpoch,
        'payload': payload,
      };

  /// Deserialise from the JSON map stored in Hive.
  factory PendingOperation.fromJson(Map<String, dynamic> json) {
    return PendingOperation(
      id: json['id'] as String,
      type: OperationType.values[json['type'] as int],
      createdAt: DateTime.fromMillisecondsSinceEpoch(json['createdAt'] as int),
      payload: (json['payload'] as Map<String, dynamic>?) ?? const {},
    );
  }
}

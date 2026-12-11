import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khetify/core/services/web_storage.dart';
import 'package:khetify/data/api/gemini_api.dart';
import 'package:khetify/domain/models/chat_model.dart';
import 'package:khetify/domain/models/scan_model.dart';
import 'package:khetify/domain/models/calendar_model.dart';

// ---------------------------------------------------------------------------
// WebChatRepository — in-memory chat history
// ---------------------------------------------------------------------------

class WebChatRepository {
  static const int _maxItems = 100;

  List<ChatMessage> loadHistory() {
    try {
      final box = WebStorage.box('chat');
      final raw = (box['messages'] as List<dynamic>?)?.cast<String>() ?? <String>[];
      if (raw.isEmpty) return [ChatMessage.welcome];
      final msgs = raw.map((s) => _deserialize(s)).whereType<ChatMessage>().toList();
      return msgs.isEmpty ? [ChatMessage.welcome] : msgs;
    } catch (_) {
      return [ChatMessage.welcome];
    }
  }

  void saveMessage(ChatMessage message) {
    try {
      final box = WebStorage.box('chat');
      final raw = (box['messages'] as List<dynamic>?)?.cast<String>() ?? <String>[];
      raw.add(_serialize(message));
      if (raw.length > _maxItems) raw.removeRange(0, raw.length - _maxItems);
      WebStorage.set('chat', 'messages', raw);
    } catch (_) {}
  }

  void saveMessages(List<ChatMessage> messages) {
    final raw = messages.map((m) => _serialize(m)).toList();
    WebStorage.set('chat', 'messages', raw);
  }

  void clearHistory() => WebStorage.delete('chat', 'messages');

  Future<ChatMessage> sendToAi(String userMessage) async {
    final response = await GeminiApi().sendMessage(userMessage);
    return ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      content: response,
      type: MessageType.ai,
      timestamp: DateTime.now(),
    );
  }

  String _serialize(ChatMessage m) => jsonEncode({
    'id': m.id, 'content': m.content, 'type': m.type.index,
    'timestamp': m.timestamp.millisecondsSinceEpoch, 'category': m.category.index,
  });

  ChatMessage? _deserialize(String json) {
    try {
      final map = jsonDecode(json) as Map<String, dynamic>;
      return ChatMessage(
        id: map['id'] as String, content: map['content'] as String,
        type: MessageType.values[map['type'] as int],
        timestamp: DateTime.fromMillisecondsSinceEpoch(map['timestamp'] as int),
        category: ChatCategory.values[map['category'] as int? ?? 0],
      );
    } catch (_) { return null; }
  }
}

final webChatRepositoryProvider = Provider<WebChatRepository>((ref) => WebChatRepository());

// ---------------------------------------------------------------------------
// WebScanRepository — in-memory scan history
// ---------------------------------------------------------------------------

class WebScanRepository {
  static const int _maxItems = 50;

  List<ScanResultModel> loadHistory() {
    try {
      final box = WebStorage.box('scans');
      final raw = (box['history'] as List<dynamic>?)?.cast<String>() ?? <String>[];
      return raw.map((s) => _deserialize(s)).whereType<ScanResultModel>().toList();
    } catch (_) { return []; }
  }

  void saveScan(ScanResultModel scan) {
    try {
      final box = WebStorage.box('scans');
      final raw = (box['history'] as List<dynamic>?)?.cast<String>() ?? <String>[];
      raw.insert(0, _serialize(scan));
      if (raw.length > _maxItems) raw.removeRange(_maxItems, raw.length);
      WebStorage.set('scans', 'history', raw);
    } catch (_) {}
  }

  void deleteScan(String id) {
    final raw = (WebStorage.box('scans')['history'] as List<dynamic>?)?.cast<String>() ?? <String>[];
    raw.removeWhere((s) {
      final map = jsonDecode(s) as Map<String, dynamic>;
      return map['id'] == id;
    });
    WebStorage.set('scans', 'history', raw);
  }

  void clearHistory() => WebStorage.delete('scans', 'history');

  String _serialize(ScanResultModel s) => jsonEncode({
    'id': s.id, 'plantName': s.plantName, 'plantHindiName': s.plantHindiName,
    'diseaseName': s.diseaseName, 'diseaseHindiName': s.diseaseHindiName,
    'confidenceScore': s.confidenceScore, 'description': s.description,
    'symptoms': s.symptoms, 'causes': s.causes, 'treatment': s.treatment,
    'organicTreatment': s.organicTreatment, 'prevention': s.prevention,
    'severity': s.severity.index, 'timestamp': s.timestamp.millisecondsSinceEpoch,
    'isHealthy': s.isHealthy,
  });

  ScanResultModel? _deserialize(String json) {
    try {
      final map = jsonDecode(json) as Map<String, dynamic>;
      return ScanResultModel(
        id: map['id'] as String, plantName: map['plantName'] as String,
        plantHindiName: map['plantHindiName'] as String? ?? '',
        diseaseName: map['diseaseName'] as String,
        diseaseHindiName: map['diseaseHindiName'] as String? ?? '',
        confidenceScore: (map['confidenceScore'] as num).toDouble(),
        description: map['description'] as String,
        symptoms: map['symptoms'] as String, causes: map['causes'] as String? ?? '',
        treatment: map['treatment'] as String,
        organicTreatment: map['organicTreatment'] as String? ?? '',
        prevention: map['prevention'] as String,
        severity: DiseaseSeverity.values[map['severity'] as int? ?? 0],
        timestamp: DateTime.fromMillisecondsSinceEpoch(map['timestamp'] as int),
        imagePath: map['imagePath'] as String?, isHealthy: map['isHealthy'] as bool? ?? false,
      );
    } catch (_) { return null; }
  }
}

final webScanRepositoryProvider = Provider<WebScanRepository>((ref) => WebScanRepository());

// ---------------------------------------------------------------------------
// WebCalendarRepository — in-memory calendar tasks
// ---------------------------------------------------------------------------

class WebCalendarRepository {
  List<FarmTask> loadTasks() {
    try {
      final box = WebStorage.box('calendar');
      final raw = (box['tasks'] as List<dynamic>?)?.cast<String>() ?? <String>[];
      if (raw.isEmpty) return FarmTask.samples;
      return raw.map((s) => _deserialize(s)).whereType<FarmTask>().toList();
    } catch (_) { return FarmTask.samples; }
  }

  void saveTasks(List<FarmTask> tasks) {
    final raw = tasks.map((t) => _serialize(t)).toList();
    WebStorage.set('calendar', 'tasks', raw);
  }

  void addTask(FarmTask task) {
    final tasks = loadTasks();
    tasks.insert(0, task);
    saveTasks(tasks);
  }

  void updateTask(FarmTask updated) {
    final tasks = loadTasks();
    final idx = tasks.indexWhere((t) => t.id == updated.id);
    if (idx >= 0) { tasks[idx] = updated; saveTasks(tasks); }
  }

  void deleteTask(String id) {
    final tasks = loadTasks();
    tasks.removeWhere((t) => t.id == id);
    saveTasks(tasks);
  }

  String _serialize(FarmTask t) => jsonEncode({
    'id': t.id, 'title': t.title, 'description': t.description,
    'date': t.date.millisecondsSinceEpoch,
    'dueDate': t.dueDate?.millisecondsSinceEpoch,
    'category': t.category.index, 'priority': t.priority.index,
    'status': t.status.index, 'cropName': t.cropName,
    'hasReminder': t.hasReminder, 'reminderMinutes': t.reminderMinutes,
  });

  FarmTask? _deserialize(String json) {
    try {
      final map = jsonDecode(json) as Map<String, dynamic>;
      return FarmTask(
        id: map['id'] as String, title: map['title'] as String,
        description: map['description'] as String? ?? '',
        date: DateTime.fromMillisecondsSinceEpoch(map['date'] as int),
        dueDate: map['dueDate'] != null
            ? DateTime.fromMillisecondsSinceEpoch(map['dueDate'] as int) : null,
        category: TaskCategory.values[map['category'] as int? ?? 0],
        priority: TaskPriority.values[map['priority'] as int? ?? 0],
        status: TaskStatus.values[map['status'] as int? ?? 0],
        cropName: map['cropName'] as String? ?? '',
        hasReminder: map['hasReminder'] as bool? ?? true,
        reminderMinutes: map['reminderMinutes'] as int? ?? 60,
      );
    } catch (_) { return null; }
  }
}

final webCalendarRepositoryProvider = Provider<WebCalendarRepository>((ref) => WebCalendarRepository());

import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class DraftService {
  static const String _draftKey = 'task_draft';

  static Future<void> saveDraft({
    required String title,
    required String description,
    required DateTime dueDate,
    required String status,
    int? blockedById,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final draft = {
      'title': title,
      'description': description,
      'dueDate': dueDate.toIso8601String(),
      'status': status,
      'blockedById': blockedById,
    };
    await prefs.setString(_draftKey, jsonEncode(draft));
  }

  static Future<Map<String, dynamic>?> loadDraft() async {
    final prefs = await SharedPreferences.getInstance();
    final draftJson = prefs.getString(_draftKey);
    if (draftJson != null) {
      return jsonDecode(draftJson);
    }
    return null;
  }

  static Future<void> clearDraft() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_draftKey);
  }
}

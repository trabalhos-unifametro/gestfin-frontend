import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class SwrCache {
  static const String _prefix = 'gestfin_swr_cache:v1:';

  static Future<dynamic> read(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('$_prefix$key');
      if (raw == null || raw.isEmpty) return null;
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded['data'];
    } catch (_) {
      return null;
    }
  }

  static Future<void> write(String key, dynamic data) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final envelope = jsonEncode({
        'updatedAt': DateTime.now().millisecondsSinceEpoch,
        'data': data,
      });
      await prefs.setString('$_prefix$key', envelope);
    } catch (_) {
      // Ignora erro de quota/storage privado
    }
  }
}

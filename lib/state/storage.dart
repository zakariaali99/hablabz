// الحفظ على الهاتف فقط، كنص JSON واحد. لا حساب ولا خادم.
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

abstract class Storage {
  Future<Map<String, dynamic>?> read();
  Future<void> write(Map<String, dynamic> data);
}

class PhoneStorage implements Storage {
  static const _key = 'hablabz';
  final _prefs = SharedPreferencesAsync();

  @override
  Future<Map<String, dynamic>?> read() async {
    final text = await _prefs.getString(_key);
    if (text == null) return null;
    try {
      return jsonDecode(text) as Map<String, dynamic>;
    } on FormatException {
      return null;
    }
  }

  @override
  Future<void> write(Map<String, dynamic> data) =>
      _prefs.setString(_key, jsonEncode(data));
}

/// للاختبارات.
class MemoryStorage implements Storage {
  String? text;

  @override
  Future<Map<String, dynamic>?> read() async =>
      text == null ? null : jsonDecode(text!) as Map<String, dynamic>;

  @override
  Future<void> write(Map<String, dynamic> data) async =>
      text = jsonEncode(data);
}

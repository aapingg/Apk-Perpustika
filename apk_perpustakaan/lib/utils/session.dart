import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class Session {
  static const String _tokenKey = 'token';
  static const String _userKey = 'user';

  // ================= TOKEN =================
  static Future<void> saveToken(String token) async {
    final pref = await SharedPreferences.getInstance();
    await pref.setString(_tokenKey, token);
  }

  static Future<String?> getToken() async {
    final pref = await SharedPreferences.getInstance();
    return pref.getString(_tokenKey);
  }

  // ================= USER =================
  static Future<void> saveUser(Map<String, dynamic> user) async {
    final pref = await SharedPreferences.getInstance();
    await pref.setString(_userKey, jsonEncode(user));
  }

  static Future<Map<String, dynamic>?> getUser() async {
    final pref = await SharedPreferences.getInstance();
    final data = pref.getString(_userKey);
    if (data == null) return null;

    try {
      return jsonDecode(data) as Map<String, dynamic>;
    } catch (_) {
      return null; // aman jika data corrupt
    }
  }

  // ================= GETTER UNTUK UI =================
  static Future<String?> getRole() async {
    final user = await getUser();
    return user?['role'] as String?;
  }

  static Future<int?> getUserId() async {
    final user = await getUser();
    return user?['id'] as int?;
  }

  static Future<String?> getName() async {
    final user = await getUser();
    return user?['nama'] as String? ?? user?['name'] as String?;
  }

  // ================= LOGIN CHECK =================
  static Future<bool> isLogin() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  // ================= CLEAR =================
  static Future<void> clear() async {
    final pref = await SharedPreferences.getInstance();
    await pref.clear();
  }

  // ================= LOGOUT =================
  static Future<void> logout() async {
    await clear();
  }
}

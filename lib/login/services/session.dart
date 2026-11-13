
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class Session {
  static String? token;
  static Map<String, dynamic>? user;

  // SAVE TOKEN
  static Future<void> saveToken(String value) async {
    final prefs = await SharedPreferences.getInstance();
    final cleanToken = value.trim();

    if (cleanToken.isEmpty) {
      throw Exception('Cannot save an empty token.');
    }

    await prefs.setString('token', cleanToken);
    token = cleanToken;

    print('SESSION: Token saved successfully.');
  }

  // GET LATEST TOKEN
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    final savedToken = prefs.getString('token');

    token = savedToken?.trim();

    if (token == null || token!.isEmpty) {
      token = null;
      return null;
    }

    return token;
  }

  // SAVE USER
  static Future<void> saveUser(Map<String, dynamic>? value) async {
    if (value == null) return;

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('user', jsonEncode(value));
    user = value;

    print('SESSION: User saved successfully.');
  }

  // GET USER
  static Future<Map<String, dynamic>?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userData = prefs.getString('user');

    if (userData == null || userData.isEmpty) {
      user = null;
      return null;
    }

    try {
      final decoded = jsonDecode(userData);

      if (decoded is Map) {
        user = Map<String, dynamic>.from(decoded);
        return user;
      }

      return null;
    } catch (e) {
      print('SESSION USER PARSE ERROR: $e');
      return null;
    }
  }

  // CHECK LOGIN
  static Future<bool> isLogin() async {
    final currentToken = await getToken();
    return currentToken != null && currentToken.isNotEmpty;
  }

  // CLEAR SESSION
  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove('token');
    await prefs.remove('user');

    token = null;
    user = null;

    print('SESSION: Cleared successfully.');
  }
}

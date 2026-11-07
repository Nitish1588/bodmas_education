import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../env.dart';

class AuthService {
  static final baseUrl = "${Env.baseUrl}/auth";

  // =========================
  // SEND OTP
  // =========================
  static Future<bool> sendOtp(String phone) async {
    try {
      final res = await http.post(
        Uri.parse("$baseUrl/send-otp"),
        headers: {"Accept": "application/json"},
        body: {"phone": phone},
      );

      print("SEND OTP STATUS: ${res.statusCode}");
      print("SEND OTP BODY: ${res.body}");

      final data = jsonDecode(res.body);

      return data["status"] == true;
    } catch (e) {
      print("SEND OTP ERROR: $e");
      return false;
    }
  }

  // =========================
  // VERIFY OTP
  // =========================
  static Future<Map<String, dynamic>?> verifyOtp(
    String phone,
    String otp,
  ) async {
    try {
      final res = await http.post(
        Uri.parse("$baseUrl/verify-otp"),
        headers: {"Accept": "application/json"},
        body: {"phone": phone, "otp": otp},
      );

      print("VERIFY OTP STATUS: ${res.statusCode}");
      print("VERIFY OTP BODY: ${res.body}");

      return jsonDecode(res.body);
    } catch (e) {
      print("VERIFY OTP ERROR: $e");
      return null;
    }
  }

  // =========================
  // GET COURSE TYPES
  // =========================
  static Future<List<Map<String, dynamic>>> getCourseTypes() async {
    try {
      final res = await http.get(
        Uri.parse("$baseUrl/course-types"),
        headers: {"Accept": "application/json"},
      );

      print("COURSE TYPES STATUS: ${res.statusCode}");
      print("COURSE TYPES BODY: ${res.body}");

      if (res.statusCode != 200) {
        return [];
      }

      final data = jsonDecode(res.body);

      if (data["status"] == true && data["data"] is List) {
        return List<Map<String, dynamic>>.from(data["data"]);
      }

      return [];
    } catch (e) {
      print("GET COURSE TYPES ERROR: $e");
      return [];
    }
  }

  // =========================
  // REGISTER
  // =========================
  static Future<Map<String, dynamic>?> register(
    String phone,
    String name,
    String email,
    int courseTypeId,
  ) async {
    try {
      final res = await http.post(
        Uri.parse("$baseUrl/register"),
        headers: {"Accept": "application/json"},
        body: {
          "phone": phone,
          "name": name,
          "email": email,
          "course_type_id": courseTypeId.toString(),
        },
      );

      print("REGISTER STATUS: ${res.statusCode}");
      print("REGISTER BODY: ${res.body}");

      return jsonDecode(res.body);
    } catch (e) {
      print("REGISTER ERROR: $e");
      return null;
    }
  }

  // =========================
  // GET USER
  // =========================
  static Future<Map<String, dynamic>?> getMe(String token) async {
    try {
      print("SENDING TOKEN: $token");

      final res = await http.get(
        Uri.parse("$baseUrl/me"),
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      print("ME STATUS: ${res.statusCode}");
      print("ME BODY: ${res.body}");

      return jsonDecode(res.body);
    } catch (e) {
      print("GET USER ERROR: $e");
      return null;
    }
  }

  // =========================
  // LOGOUT
  // =========================
  static Future<bool> logout(String token) async {
    try {
      final res = await http.post(
        Uri.parse("$baseUrl/logout"),
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      final data = jsonDecode(res.body);

      return data["status"] == true;
    } catch (e) {
      print("LOGOUT ERROR: $e");
      return false;
    }
  }
}

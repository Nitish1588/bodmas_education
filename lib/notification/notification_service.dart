import 'dart:convert';
import 'package:http/http.dart' as http;
import '../env.dart';

class NotificationService {
  static final String url = "${Env.baseUrlApi}/notifications";

  static Future<List<dynamic>> fetchNotifications() async {
    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    throw Exception("Notification API Failed");
  }
}

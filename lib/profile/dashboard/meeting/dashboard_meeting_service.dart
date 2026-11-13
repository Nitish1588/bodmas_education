import 'dart:convert';
import 'package:bodmas_education/env.dart';
import 'package:bodmas_education/login/services/session.dart';
import 'package:bodmas_education/meeting/meeting_model.dart';
import 'package:http/http.dart' as http;



class DashboardMeetingService {
  static String get _baseUrl =>
      Env.baseUrl.replaceAll(RegExp(r'/$'), '');

  static Future<Map<String, String>> _headers({
    bool jsonContent = false,
  }) async {
    final token = await Session.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Session expired. Please login again.');
    }

    return {
      'Accept': 'application/json',
      if (jsonContent) 'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  static Map<String, dynamic> _decode(http.Response response) {
    if (response.statusCode == 401) {
      throw Exception('Session expired. Please login again.');
    }

    try {
      final decoded = jsonDecode(response.body);

      if (decoded is Map<String, dynamic>) {
        return decoded;
      }

      throw Exception('Invalid server response.');
    } on FormatException {
      throw Exception('Invalid server response.');
    }
  }

  // GET: Available courses, time slots and mentorship
  static Future<DashboardMeetingAvailability> getAvailability({
    required DateTime date,
  }) async {
    try {
      final formattedDate =
          '${date.year.toString().padLeft(4, '0')}-'
          '${date.month.toString().padLeft(2, '0')}-'
          '${date.day.toString().padLeft(2, '0')}';

      final uri = Uri.parse(
        '$_baseUrl/student/video-meetings/available',
      ).replace(
        queryParameters: {'date': formattedDate},
      );

      final response = await http.get(
        uri,
        headers: await _headers(),
      );

      final result = _decode(response);

      if (response.statusCode == 200 &&
          result['status'] == true) {
        return DashboardMeetingAvailability.fromJson(result);
      }

      throw Exception(
        result['message']?.toString() ??
            'Unable to load available meetings.',
      );
    } on http.ClientException {
      throw Exception('Please check your internet connection.');
    }
  }

  // POST: Book dashboard meeting
  static Future<Map<String, dynamic>> bookMeeting({
    required int courseId,
    required String date,
    required int timeSlotId,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(
          '$_baseUrl/student/video-meetings/book',
        ),
        headers: await _headers(jsonContent: true),
        body: jsonEncode({
          'course_id': courseId,
          'date': date,
          'time_slot_id': timeSlotId,
        }),
      );

      final result = _decode(response);

      if ((response.statusCode == 200 ||
          response.statusCode == 201) &&
          result['status'] == true) {
        return result;
      }

      throw Exception(
        result['message']?.toString() ??
            'Unable to book meeting.',
      );
    } on http.ClientException {
      throw Exception('Please check your internet connection.');
    }
  }
}

class DashboardMeetingAvailability {
  final String selectedDate;
  final List<CourseModel> courses;
  final List<TimeSlotModel> timeSlots;
  final MentorshipInfo mentorship;

  const DashboardMeetingAvailability({
    required this.selectedDate,
    required this.courses,
    required this.timeSlots,
    required this.mentorship,
  });

  factory DashboardMeetingAvailability.fromJson(
      Map<String, dynamic> json,
      ) {
    final data = json['data'] is Map
        ? Map<String, dynamic>.from(json['data'])
        : <String, dynamic>{};

    final rawCourses = data['courses'] is List
        ? data['courses'] as List
        : [];

    final rawSlots = data['time_slots'] is List
        ? data['time_slots'] as List
        : [];

    return DashboardMeetingAvailability(
      selectedDate: data['selected_date']?.toString() ?? '',
      courses: rawCourses
          .whereType<Map>()
          .map(
            (item) => CourseModel.fromJson(
          Map<String, dynamic>.from(item),
        ),
      )
          .toList(),
      timeSlots: rawSlots
          .whereType<Map>()
          .map(
            (item) => TimeSlotModel.fromJson(
          Map<String, dynamic>.from(item),
        ),
      )
          .where(
            (slot) =>
        slot.status.toLowerCase() == 'available',
      )
          .toList(),
      mentorship: MentorshipInfo.fromJson(
        data['mentorship'] is Map
            ? Map<String, dynamic>.from(data['mentorship'])
            : {},
      ),
    );
  }
}

class MentorshipInfo {
  final bool hasMentorship;
  final int totalMeetings;
  final int usedMeetings;
  final int remainingMeetings;
  final bool canBook;

  const MentorshipInfo({
    required this.hasMentorship,
    required this.totalMeetings,
    required this.usedMeetings,
    required this.remainingMeetings,
    required this.canBook,
  });

  factory MentorshipInfo.fromJson(Map<String, dynamic> json) {
    return MentorshipInfo(
      hasMentorship: json['has_mentorship'] == true,
      totalMeetings:
      int.tryParse('${json['total_meetings'] ?? 0}') ?? 0,
      usedMeetings:
      int.tryParse('${json['used_meetings'] ?? 0}') ?? 0,
      remainingMeetings:
      int.tryParse('${json['remaining_meetings'] ?? 0}') ?? 0,
      canBook: json['can_book_under_mentorship'] == true,
    );
  }
}

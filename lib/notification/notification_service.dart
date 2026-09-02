import 'dart:convert';

import 'package:http/http.dart' as http;

import '../env.dart';
import 'model/notification_model.dart';

class NotificationService {
  NotificationService._();

  /// ============================================================
  /// FETCH NOTIFICATIONS
  ///
  /// No filters:
  /// GET /notifications?page=1
  ///
  /// With filters:
  /// GET /notifications/filter?state_id=29&course_id=1...
  /// ============================================================

  static Future<NotificationPage> fetchNotifications({
    int page = 1,
    List<int> stateIds = const [],
    List<int> courseIds = const [],
    List<int> noticeTypeIds = const [],
    List<int> roundIds = const [],
  }) async {
    try {
      final bool hasFilters =
          stateIds.isNotEmpty ||
          courseIds.isNotEmpty ||
          noticeTypeIds.isNotEmpty ||
          roundIds.isNotEmpty;

      // ==========================================================
      // BASE URL
      // ==========================================================

      String url = '${Env.baseUrlApi}/notifications';

      // ==========================================================
      // FILTER API
      // ==========================================================

      if (hasFilters) {
        url = '$url/filter';

        final queryParams = <String>[];

        // --------------------------------------------------------
        // STATE
        // --------------------------------------------------------

        for (final id in stateIds) {
          queryParams.add('state_id=$id');
        }

        // --------------------------------------------------------
        // COURSE
        // --------------------------------------------------------

        for (final id in courseIds) {
          queryParams.add('course_id=$id');
        }

        // --------------------------------------------------------
        // NOTICE TYPE
        // --------------------------------------------------------

        for (final id in noticeTypeIds) {
          queryParams.add('notice_type_id=$id');
        }

        // --------------------------------------------------------
        // ROUND
        // API expects: round
        // --------------------------------------------------------

        for (final id in roundIds) {
          queryParams.add('round=$id');
        }

        // --------------------------------------------------------
        // PAGINATION
        // --------------------------------------------------------

        queryParams.add('page=$page');

        url = '$url?${queryParams.join('&')}';
      }
      // ==========================================================
      // NORMAL API
      // ==========================================================
      else {
        url = '$url?page=$page';
      }

      // ==========================================================
      // DEBUG
      // ==========================================================

      print('');
      print('==============================================');
      print('NOTIFICATION REQUEST');
      print('FILTERED: $hasFilters');
      print('URL: $url');
      print('==============================================');

      // ==========================================================
      // REQUEST
      // ==========================================================

      final response = await http.get(
        Uri.parse(url),
        headers: const {'Accept': 'application/json'},
      );

      print('STATUS CODE: ${response.statusCode}');

      print('RESPONSE LENGTH: ${response.body.length}');

      // ==========================================================
      // HTTP ERROR
      // ==========================================================

      if (response.statusCode != 200) {
        throw NotificationApiException(
          message: 'API failed with status ${response.statusCode}',
          statusCode: response.statusCode,
        );
      }

      // ==========================================================
      // JSON
      // ==========================================================

      final dynamic decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw const NotificationApiException(message: 'Invalid API response');
      }

      // ==========================================================
      // API SUCCESS
      // ==========================================================

      if (decoded['success'] != true) {
        throw NotificationApiException(
          message:
              decoded['message']?.toString() ?? 'Failed to fetch notifications',
        );
      }

      // ==========================================================
      // PARSE RESPONSE
      // ==========================================================

      return NotificationPage.fromJson(decoded);
    } catch (e, stackTrace) {
      print('');
      print('==============================================');
      print('NOTIFICATION API ERROR');
      print(e);
      print(stackTrace);
      print('==============================================');

      rethrow;
    }
  }
}

class NotificationApiException implements Exception {
  final String message;
  final int? statusCode;

  const NotificationApiException({required this.message, this.statusCode});

  @override
  String toString() {
    if (statusCode != null) {
      return 'NotificationApiException($statusCode): $message';
    }

    return 'NotificationApiException: $message';
  }
}

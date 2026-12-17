import 'dart:convert';
import 'package:bodmas_education/profile/models/student_payment_model.dart';
import 'package:http/http.dart' as http;
import '../env.dart';
import '../login/services/session.dart';
import '../profile/models/dashboard_service_model.dart';

class StudentDashboardService {
  static String get _baseUrl =>
      Env.baseUrl.replaceAll(RegExp(r'/$'), '');

  static Future<Map<String, String>> _authorizedHeaders({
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

  static Map<String, dynamic> _decodeResponse(
      http.Response response,
      ) {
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


  static Future<StudentDashboard> getDashboard() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/student/dashboard'),
        headers: await _authorizedHeaders(),
      );

      final responseData = _decodeResponse(response);

      if (response.statusCode == 200 &&
          responseData['status'] == true) {
        return StudentDashboard.fromJson(responseData);
      }

      throw Exception(
        responseData['message']?.toString() ??
            'Unable to load dashboard.',
      );
    } on http.ClientException {
      throw Exception('Please check your internet connection.');
    }
  }





  // --------------------------------------------------
  // GET: PARTICULAR SERVICE BY SLUG
  // --------------------------------------------------


  static Future<StudentServiceDetail> getServiceDetails(
      String slug,
      ) async {
    try {
      final uri = Uri.parse(
        '$_baseUrl/student/services/${Uri.encodeComponent(slug)}',
      );

      final response = await http.get(
        uri,
        headers: await _authorizedHeaders(),
      );

      final responseData = _decodeResponse(response);

      if (response.statusCode == 200 &&
          responseData['status'] == true) {
        return StudentServiceDetail.fromJson(responseData);
      }

      throw Exception(
        responseData['message']?.toString() ??
            'Unable to load service details.',
      );
    } on http.ClientException {
      throw Exception('Please check your internet connection.');
    }
  }


  static Future<Map<String, dynamic>> getServiceNoticesPage(
      String slug,
      int page,
      ) async {
    final uri = Uri.parse(
      '$_baseUrl/student/services/${Uri.encodeComponent(slug)}',
    ).replace(
      queryParameters: {'page': page.toString()},
    );

    final response = await http.get(
      uri,
      headers: await _authorizedHeaders(),
    );

    final responseData = _decodeResponse(response);

    if (response.statusCode != 200 || responseData['status'] != true) {
      throw Exception(
        responseData['message']?.toString() ??
            'Unable to load more notifications.',
      );
    }

    final data = responseData['data'];

    if (data is! Map || data['notices'] is! Map) {
      throw Exception('Invalid notification pagination response.');
    }

    return Map<String, dynamic>.from(data['notices'] as Map);
  }


// ADD INSIDE StudentDashboardService

  static Future<Map<String, dynamic>> getNotificationPage({
    required int page,
  }) async {
    final response = await http.get(
      Uri.parse(
        '$_baseUrl/student/services/notification-alert?page=$page',
      ),
      headers: await _authorizedHeaders(),
    );

    final result = _decodeResponse(response);

    if (response.statusCode == 200 && result['status'] == true) {
      final data = result['data'];

      if (data is Map && data['notices'] is Map) {
        return Map<String, dynamic>.from(data['notices']);
      }
    }

    throw Exception(
      result['message']?.toString() ?? 'Unable to load more notices.',
    );
  }


  // --------------------------------------------------
  // POST: APPLY COUPON
  // --------------------------------------------------


  static Future<CouponApplyResult> applyCoupon({
    required int serviceId,
    required String couponCode,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/student/coupon/apply'),
        headers: await _authorizedHeaders(jsonContent: true),
        body: jsonEncode({
          'service_id': serviceId,
          'coupon_code': couponCode.trim(),
        }),
      );

      final result = _decodeResponse(response);

      if (response.statusCode == 200 &&
          result['status'] == true) {
        return CouponApplyResult.fromJson(result);
      }

      throw Exception(
        result['message']?.toString() ?? 'Unable to apply coupon.',
      );
    } on http.ClientException {
      throw Exception('Please check your internet connection.');
    }
  }


  // --------------------------------------------------
  // CREATE PAYMENT ORDER
  // --------------------------------------------------


  static Future<CreatePaymentOrder> createPaymentOrder({
    required int serviceId,
    String? couponCode,
  }) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/student/payment/create-order'),
      headers: await _authorizedHeaders(jsonContent: true),
      body: jsonEncode({
        'service_id': serviceId,
        'coupon_code': couponCode?.trim().isNotEmpty == true
            ? couponCode!.trim()
            : null,
      }),
    );

    final result = _decodeResponse(response);

    if (response.statusCode == 200 &&
        result['status'] == true) {
      return CreatePaymentOrder.fromJson(result);
    }

    throw Exception(
      result['message']?.toString() ??
          'Unable to create payment order.',
    );
  }

  // --------------------------------------------------
  // VERIFY RAZORPAY PAYMENT
  // --------------------------------------------------


  static Future<bool> verifyPayment({
    required int serviceId,
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  }) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/student/payment/verify'),
      headers: await _authorizedHeaders(jsonContent: true),
      body: jsonEncode({
        'service_id': serviceId,
        'razorpay_order_id': razorpayOrderId,
        'razorpay_payment_id': razorpayPaymentId,
        'razorpay_signature': razorpaySignature,
      }),
    );

    final result = _decodeResponse(response);

    if (response.statusCode == 200 &&
        result['status'] == true) {
      return true;
    }

    throw Exception(
      result['message']?.toString() ??
          'Payment verification failed.',
    );
  }


  // --------------------------------------------------
  // GET PAYMENT HISTORY
  // --------------------------------------------------


  static Future<PaymentHistoryResponse> getPaymentHistory({
    int page = 1,
  }) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/student/payment/history?page=$page'),
      headers: await _authorizedHeaders(),
    );

    final result = _decodeResponse(response);

    if (response.statusCode == 200 &&
        result['status'] == true) {
      return PaymentHistoryResponse.fromJson(result);
    }

    throw Exception(
      result['message']?.toString() ??
          'Unable to load payment history.',
    );
  }


}

import 'dart:convert';
import 'package:bodmas_education/profile/models/student_payment_model.dart';
import 'package:http/http.dart' as http;
import '../env.dart';
import '../login/services/session.dart';
import '../profile/models/dashboard_service_model.dart';

class StudentDashboardService {
  static Future<StudentDashboard> getDashboard() async {
    try {
      final token = await Session.getToken();

      if (token == null || token.isEmpty) {
        throw Exception('Session expired. Please login again.');
      }

      final baseUrl = Env.baseUrl.replaceAll(
        RegExp(r'/$'),
        '',
      );

      final uri = Uri.parse(
        '$baseUrl/student/dashboard',
      );

      final response = await http.get(
        uri,
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final Map<String, dynamic> responseData =
      jsonDecode(response.body);

      if (response.statusCode == 200) {
        final dashboard = StudentDashboard.fromJson(
          responseData,
        );

        if (!dashboard.status) {
          throw Exception(
            dashboard.message.isNotEmpty
                ? dashboard.message
                : 'Unable to load dashboard.',
          );
        }

        return dashboard;
      }

      if (response.statusCode == 401) {
        throw Exception(
          'Session expired. Please login again.',
        );
      }

      throw Exception(
        responseData['message']?.toString() ??
            'Something went wrong. Please try again.',
      );
    } catch (e) {
      if (e is FormatException) {
        throw Exception('Invalid response received from server.');
      }

      if (e is http.ClientException) {
        throw Exception('Please check your internet connection.');
      }

      rethrow;
    }
  }


  // --------------------------------------------------
  // GET: PARTICULAR SERVICE BY SLUG
  // --------------------------------------------------

  static Future<StudentServiceDetail> getServiceDetails(
      String slug,
      ) async {
    try {
      final token = await Session.getToken();

      if (token == null || token.isEmpty) {
        throw Exception('Session expired. Please login again.');
      }

      final baseUrl = Env.baseUrl.replaceAll(
        RegExp(r'/$'),
        '',
      );

      final uri = Uri.parse(
        '$baseUrl/student/services/${Uri.encodeComponent(slug)}',
      );

      final response = await http.get(
        uri,
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final Map<String, dynamic> responseData =
      jsonDecode(response.body);

      if (response.statusCode == 200 &&
          responseData['status'] == true) {
        return StudentServiceDetail.fromJson(responseData);
      }

      if (response.statusCode == 401) {
        throw Exception('Session expired. Please login again.');
      }

      throw Exception(
        responseData['message']?.toString() ??
            'Unable to load service details.',
      );
    } on FormatException {
      throw Exception('Invalid server response.');
    } on http.ClientException {
      throw Exception('Please check your internet connection.');
    }
  }

  // --------------------------------------------------
  // POST: APPLY COUPON
  // --------------------------------------------------

  static Future<CouponApplyResult> applyCoupon({
    required int serviceId,
    required String couponCode,
  }) async {
    try {
      final token = await Session.getToken();

      if (token == null || token.isEmpty) {
        throw Exception('Session expired. Please login again.');
      }

      final baseUrl = Env.baseUrl.replaceAll(
        RegExp(r'/$'),
        '',
      );

      final uri = Uri.parse(
        '$baseUrl/student/coupon/apply',
      );

      final response = await http.post(
        uri,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'service_id': serviceId,
          'coupon_code': couponCode.trim(),
        }),
      );

      final Map<String, dynamic> responseData =
      jsonDecode(response.body);

      if (response.statusCode == 200 &&
          responseData['status'] == true) {
        return CouponApplyResult.fromJson(responseData);
      }

      if (response.statusCode == 401) {
        throw Exception('Session expired. Please login again.');
      }

      throw Exception(
        responseData['message']?.toString() ??
            'Unable to apply coupon.',
      );
    } on FormatException {
      throw Exception('Invalid server response.');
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
    final token = await Session.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Session expired. Please login again.');
    }

    final baseUrl = Env.baseUrl.replaceAll(RegExp(r'/$'), '');

    final response = await http.post(
      Uri.parse('$baseUrl/student/payment/create-order'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'service_id': serviceId,
        'coupon_code': couponCode?.trim().isNotEmpty == true
            ? couponCode!.trim()
            : null,
      }),
    );

    final result = jsonDecode(response.body);

    if (response.statusCode == 200 &&
        result['status'] == true) {
      return CreatePaymentOrder.fromJson(result);
    }

    throw Exception(
      result['message'] ?? 'Unable to create payment order.',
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
    final token = await Session.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Session expired. Please login again.');
    }

    final baseUrl = Env.baseUrl.replaceAll(RegExp(r'/$'), '');

    final response = await http.post(
      Uri.parse('$baseUrl/student/payment/verify'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'service_id': serviceId,
        'razorpay_order_id': razorpayOrderId,
        'razorpay_payment_id': razorpayPaymentId,
        'razorpay_signature': razorpaySignature,
      }),
    );

    final result = jsonDecode(response.body);

    if (response.statusCode == 200 &&
        result['status'] == true) {
      return true;
    }

    throw Exception(
      result['message'] ?? 'Payment verification failed.',
    );
  }

  // --------------------------------------------------
  // GET PAYMENT HISTORY
  // --------------------------------------------------

  static Future<PaymentHistoryResponse> getPaymentHistory({
    int page = 1,
  }) async {
    final token = await Session.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Session expired. Please login again.');
    }

    final baseUrl = Env.baseUrl.replaceAll(RegExp(r'/$'), '');

    final response = await http.get(
      Uri.parse(
        '$baseUrl/student/payment/history?page=$page',
      ),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    final result = jsonDecode(response.body);

    if (response.statusCode == 200 &&
        result['status'] == true) {
      return PaymentHistoryResponse.fromJson(result);
    }

    throw Exception(
      result['message'] ?? 'Unable to load payment history.',
    );
  }

}

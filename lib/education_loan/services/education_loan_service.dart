import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/education_loan_request.dart';
import '../models/education_loan_response.dart';

class EducationLoanService {
  EducationLoanService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static final Uri _endpoint = Uri.parse(
    'https://bodmaseducation.com/api/v1/education-loans/calculate',
  );

  Future<EducationLoanResult> calculate(EducationLoanRequest request) async {
    final http.Response response;
    try {
      response = await _client
          .post(
            _endpoint,
            headers: const {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
            body: jsonEncode(request.toJson()),
          )
          .timeout(const Duration(seconds: 30));
    } catch (e) {
      throw EducationLoanApiException(
        'Network error. Internet connection check karke dobara try karein.',
      );
    }

    Map<String, dynamic> decoded;
    try {
      final body = jsonDecode(response.body);
      if (body is! Map<String, dynamic>) {
        throw const FormatException();
      }
      decoded = body;
    } catch (_) {
      throw EducationLoanApiException(
        'Server se valid response nahi mila (HTTP ${response.statusCode}).',
      );
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final errors = decoded['errors'];
      String message = (decoded['message'] ?? 'Loan calculation failed.').toString();
      if (errors is Map && errors.isNotEmpty) {
        final first = errors.values.first;
        if (first is List && first.isNotEmpty) message = first.first.toString();
      }
      throw EducationLoanApiException(message);
    }

    final parsed = EducationLoanResponse.fromJson(decoded);
    if (!parsed.success) {
      throw EducationLoanApiException(parsed.message);
    }
    return parsed.data;
  }

  void dispose() => _client.close();
}

class EducationLoanApiException implements Exception {
  final String message;
  const EducationLoanApiException(this.message);

  @override
  String toString() => message;
}

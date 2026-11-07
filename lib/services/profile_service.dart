import 'package:dio/dio.dart';
import '../env.dart';

class ProfileService {
  ProfileService({Dio? dio})
      : _dio = dio ??
      Dio(
        BaseOptions(
          baseUrl: Env.baseUrlApi,
          headers: {
            'Accept': 'application/json',
          },
          connectTimeout: const Duration(seconds: 20),
          receiveTimeout: const Duration(seconds: 20),
        ),
      );

  final Dio _dio;

  // ------------------------------------------------------------
  // STEP 1
  // ------------------------------------------------------------

  Future<bool> saveStep1({
    required String token,
    required int stateId,
    required String category,
    required String fatherName,
    required String fatherOccupation,
  }) async {
    try {
      final response = await _dio.post(
        '/auth/profile/step-1',
        data: {
          'state': stateId,
          'category': category,
          'father_name': fatherName,
          'father_occupation': fatherOccupation,
        },
        options: Options(
          headers: {
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
          },
        ),
      );

      final data = response.data;

      if (response.statusCode == 200 &&
          data is Map &&
          data['status'] == true) {
        return true;
      }

      throw Exception(
        data is Map && data['message'] != null
            ? data['message'].toString()
            : 'Unable to save profile step 1.',
      );
    } on DioException catch (e) {
      final responseData = e.response?.data;

      if (responseData is Map && responseData['message'] != null) {
        throw Exception(responseData['message'].toString());
      }

      throw Exception(
        e.message ?? 'Something went wrong while saving profile.',
      );
    }
  }

  // ------------------------------------------------------------
  // STEP 2
  // ------------------------------------------------------------

  Future<bool> saveStep2({
    required String token,
    required String gender,
    required List<int> notificationStateIds,
  }) async {
    try {
      final response = await _dio.post(
        '/auth/profile/step-2',
        data: {
          'gender': gender,
          'notification_state': notificationStateIds,
        },
        options: Options(
          headers: {
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
          },
        ),
      );

      final data = response.data;

      if (response.statusCode == 200 &&
          data is Map &&
          data['status'] == true) {
        return true;
      }

      throw Exception(
        data is Map && data['message'] != null
            ? data['message'].toString()
            : 'Unable to complete profile.',
      );
    } on DioException catch (e) {
      final responseData = e.response?.data;

      if (responseData is Map && responseData['message'] != null) {
        throw Exception(responseData['message'].toString());
      }

      throw Exception(
        e.message ?? 'Something went wrong while completing profile.',
      );
    }
  }
}
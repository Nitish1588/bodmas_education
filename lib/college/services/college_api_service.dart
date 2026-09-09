import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../env.dart';
import '../data/college_dummy_data.dart';
import '../models/college_filter_model.dart';
import '../models/college_model.dart';
import '../models/college_detail_model.dart';

class CollegeApiException implements Exception {
  final String message;
  static const bool useDummyData = false;
  CollegeApiException(this.message);

  @override
  String toString() => message;
}

class CollegeListResponse {
  final List<CollegeModel> colleges;
  final List<CollegeFilterModel> states;
  final List<CollegeFilterModel> courses;

  final int currentPage;
  final int perPage;
  final bool hasMorePages;

  CollegeListResponse({
    required this.colleges,
    required this.states,
    required this.courses,
    required this.currentPage,
    required this.perPage,
    required this.hasMorePages,
  });
}

class CollegeDetailResponse {
  final CollegeModel college;
  final List<CollegeCourseModel> courses;
  final List<CollegeFeeModel> fees;
  final List<CollegeSeatModel> seats;
  final List<CollegeCounsellingModel> counsellings;

  CollegeDetailResponse({
    required this.college,
    required this.courses,
    required this.fees,
    required this.seats,
    required this.counsellings,
  });
}

class CollegeApiService {
  static final String _baseUrl = '${Env.baseUrlApi}/colleges';
  static const bool useDummyData = false;
  Future<CollegeListResponse> getColleges({
    int page = 1,
    String? search,
    int? stateId,
    int? courseId,
  }) async {
    try {
      if (useDummyData) {
        await Future.delayed(const Duration(milliseconds: 700));

        return CollegeListResponse(
          colleges: CollegeDummyData.colleges,
          states: [
            CollegeFilterModel(id: 11, name: 'Karnataka'),
            CollegeFilterModel(id: 12, name: 'Kerala'),
            CollegeFilterModel(id: 26, name: 'Uttar Pradesh'),
            CollegeFilterModel(id: 33, name: 'Delhi (GGSIPU)'),
            CollegeFilterModel(id: 21, name: 'Rajasthan'),
          ],
          courses: [
            CollegeFilterModel(id: 1, name: 'MBBS'),
            CollegeFilterModel(id: 2, name: 'BDS'),
            CollegeFilterModel(id: 15, name: 'MD/MS'),
            CollegeFilterModel(id: 16, name: 'MDS'),
          ],
          currentPage: 1,
          perPage: 6,
          hasMorePages: false,
        );
      }
      final queryParameters = <String, String>{'page': '$page'};

      if (search != null && search.trim().isNotEmpty) {
        queryParameters['search'] = search.trim();
      }

      if (stateId != null) {
        queryParameters['state_id'] = '$stateId';
      }

      if (courseId != null) {
        queryParameters['course_id'] = '$courseId';
      }

      final uri = Uri.parse(_baseUrl).replace(queryParameters: queryParameters);

      final response = await http
          .get(uri, headers: {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 20));

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw CollegeApiException(
          'Unable to load colleges (${response.statusCode})',
        );
      }

      final decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw CollegeApiException('Invalid server response.');
      }

      if (decoded['success'] != true) {
        throw CollegeApiException(
          decoded['message']?.toString() ?? 'Unable to fetch colleges.',
        );
      }

      final data = decoded['data'];

      if (data is! Map) {
        throw CollegeApiException('College data is missing.');
      }

      final collegesJson = data['colleges'];

      final colleges = <CollegeModel>[];

      if (collegesJson is List) {
        for (final item in collegesJson) {
          if (item is Map) {
            colleges.add(
              CollegeModel.fromJson(Map<String, dynamic>.from(item)),
            );
          }
        }
      }

      final filters = data['filters'];

      final states = <CollegeFilterModel>[];
      final courses = <CollegeFilterModel>[];

      if (filters is Map) {
        final statesJson = filters['states'];

        if (statesJson is List) {
          for (final item in statesJson) {
            if (item is Map) {
              states.add(
                CollegeFilterModel.fromJson(Map<String, dynamic>.from(item)),
              );
            }
          }
        }

        final coursesJson = filters['courses'];

        if (coursesJson is List) {
          for (final item in coursesJson) {
            if (item is Map) {
              courses.add(
                CollegeFilterModel.fromJson(Map<String, dynamic>.from(item)),
              );
            }
          }
        }
      }

      final pagination = data['pagination'];

      int currentPage = page;
      int perPage = colleges.length;
      bool hasMorePages = false;

      if (pagination is Map) {
        currentPage = int.tryParse('${pagination['current_page']}') ?? page;

        perPage = int.tryParse('${pagination['per_page']}') ?? colleges.length;

        hasMorePages = pagination['has_more_pages'] == true;
      }

      return CollegeListResponse(
        colleges: colleges,
        states: states,
        courses: courses,
        currentPage: currentPage,
        perPage: perPage,
        hasMorePages: hasMorePages,
      );
    } on CollegeApiException {
      rethrow;
    } catch (e) {
      throw CollegeApiException('Something went wrong while loading colleges.');
    }
  }

  Future<CollegeDetailResponse> getCollegeDetails(String slug) async {
    try {
      if (useDummyData) {
        await Future.delayed(const Duration(milliseconds: 500));

        final data = CollegeDummyData.details[slug];

        if (data == null) {
          throw CollegeApiException('College details not found.');
        }

        return data;
      }
      final uri = Uri.parse('$_baseUrl/${Uri.encodeComponent(slug)}');

      final response = await http
          .get(uri, headers: {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 20));

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw CollegeApiException(
          'Unable to load college details (${response.statusCode})',
        );
      }

      final decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw CollegeApiException('Invalid server response.');
      }

      if (decoded['success'] != true) {
        throw CollegeApiException(
          decoded['message']?.toString() ?? 'Unable to fetch college details.',
        );
      }

      final data = decoded['data'];

      if (data is! Map) {
        throw CollegeApiException('College details are missing.');
      }

      final dataMap = Map<String, dynamic>.from(data);

      final college = CollegeModel.fromJson(dataMap);

      final collegeCourses = <CollegeCourseModel>[];

      final coursesJson = dataMap['college_courses'];

      if (coursesJson is List) {
        for (final item in coursesJson) {
          if (item is Map) {
            collegeCourses.add(
              CollegeCourseModel.fromJson(Map<String, dynamic>.from(item)),
            );
          }
        }
      }

      final fees = <CollegeFeeModel>[];

      final feesJson = dataMap['fees'];

      if (feesJson is List) {
        for (final item in feesJson) {
          if (item is Map) {
            fees.add(CollegeFeeModel(Map<String, dynamic>.from(item)));
          }
        }
      }

      final seats = <CollegeSeatModel>[];

      final seatsJson = dataMap['seats'];

      if (seatsJson is List) {
        for (final item in seatsJson) {
          if (item is Map) {
            seats.add(CollegeSeatModel(Map<String, dynamic>.from(item)));
          }
        }
      }

      final counsellings = <CollegeCounsellingModel>[];

      final counsellingJson = dataMap['counsellings'];

      if (counsellingJson is List) {
        for (final item in counsellingJson) {
          if (item is Map) {
            counsellings.add(
              CollegeCounsellingModel(Map<String, dynamic>.from(item)),
            );
          }
        }
      }

      return CollegeDetailResponse(
        college: college,
        courses: collegeCourses,
        fees: fees,
        seats: seats,
        counsellings: counsellings,
      );
    } on CollegeApiException {
      rethrow;
    } catch (e) {
      throw CollegeApiException(
        'Something went wrong while loading college details.',
      );
    }
  }
}

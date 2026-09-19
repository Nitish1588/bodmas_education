import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../env.dart';
import '../data/college_dummy_data.dart';
import '../models/college_filter_model.dart';
import '../models/college_model.dart';
import '../models/college_detail_model.dart';

class CollegeApiException implements Exception {
  final String message;

  CollegeApiException(this.message);

  @override
  String toString() => message;
}

class CollegeListResponse {
  final List<CollegeModel> colleges;
  final List<CollegeStateFilter> states;
  final List<CollegeCourseFilter> courses;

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

  // ============================================================
  // COLLEGE LIST
  // ============================================================

  Future<CollegeListResponse> getColleges({
    int page = 1,
    String? search,
    int? stateId,
    int? courseId,
    String? type,
  }) async {
    try {
      // ----------------------------------------------------------
      // DUMMY DATA
      // ----------------------------------------------------------

      if (useDummyData) {
        await Future.delayed(const Duration(milliseconds: 700));

        return CollegeListResponse(
          colleges: CollegeDummyData.colleges,
          states: const [],
          courses: const [],
          currentPage: 1,
          perPage: CollegeDummyData.colleges.length,
          hasMorePages: false,
        );
      }

      // ----------------------------------------------------------
      // QUERY PARAMETERS
      // ----------------------------------------------------------

      final queryParameters = <String, String>{'page': page.toString()};

      if (search != null && search.trim().isNotEmpty) {
        queryParameters['search'] = search.trim();
      }

      if (stateId != null) {
        queryParameters['state_id'] = stateId.toString();
      }

      if (courseId != null) {
        queryParameters['course_id'] = courseId.toString();
      }

      if (type != null &&
          type.trim().isNotEmpty &&
          type.trim().toLowerCase() != 'all') {
        queryParameters['type'] = type.trim();
      }

      // ----------------------------------------------------------
      // BUILD URL
      // ----------------------------------------------------------

      final uri = Uri.parse(_baseUrl).replace(queryParameters: queryParameters);

      // Debug ke liye useful
      // ignore: avoid_print
      print('College API URL: $uri');

      // ----------------------------------------------------------
      // API REQUEST
      // ----------------------------------------------------------

      final response = await http
          .get(uri, headers: const {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 20));

      // ----------------------------------------------------------
      // STATUS CHECK
      // ----------------------------------------------------------

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw CollegeApiException(
          'Unable to load colleges (${response.statusCode})',
        );
      }

      // ----------------------------------------------------------
      // JSON DECODE
      // ----------------------------------------------------------

      final decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw CollegeApiException('Invalid server response.');
      }

      if (decoded['success'] != true) {
        throw CollegeApiException(
          decoded['message']?.toString() ?? 'Unable to fetch colleges.',
        );
      }

      // ----------------------------------------------------------
      // DATA
      // ----------------------------------------------------------

      final data = decoded['data'];

      if (data is! Map) {
        throw CollegeApiException('College data is missing.');
      }

      final dataMap = Map<String, dynamic>.from(data);

      // ==========================================================
      // COLLEGES
      // ==========================================================

      final colleges = <CollegeModel>[];

      final collegesJson = dataMap['colleges'];

      if (collegesJson is List) {
        for (final item in collegesJson) {
          if (item is Map) {
            try {
              colleges.add(
                CollegeModel.fromJson(Map<String, dynamic>.from(item)),
              );
            } catch (_) {
              // Invalid single college ko skip karenge.
            }
          }
        }
      }

      // ==========================================================
      // FILTERS
      // ==========================================================

      final states = <CollegeStateFilter>[];
      final courses = <CollegeCourseFilter>[];

      final filters = dataMap['filters'];

      if (filters is Map) {
        final filtersMap = Map<String, dynamic>.from(filters);

        // --------------------------------------------------------
        // STATES
        // --------------------------------------------------------

        final statesJson = filtersMap['states'];

        if (statesJson is List) {
          for (final item in statesJson) {
            if (item is Map) {
              try {
                final state = CollegeStateFilter.fromJson(
                  Map<String, dynamic>.from(item),
                );

                if (state.id != 0 && state.name.trim().isNotEmpty) {
                  states.add(state);
                }
              } catch (_) {
                // Invalid state ko skip karenge.
              }
            }
          }
        }

        // --------------------------------------------------------
        // COURSES
        // --------------------------------------------------------

        final coursesJson = filtersMap['courses'];

        if (coursesJson is List) {
          for (final item in coursesJson) {
            if (item is Map) {
              try {
                final course = CollegeCourseFilter.fromJson(
                  Map<String, dynamic>.from(item),
                );

                if (course.id != 0 && course.title.trim().isNotEmpty) {
                  courses.add(course);
                }
              } catch (_) {
                // Invalid course ko skip karenge.
              }
            }
          }
        }
      }

      // ==========================================================
      // PAGINATION
      // ==========================================================

      final pagination = dataMap['pagination'];

      int currentPage = page;
      int perPage = colleges.length;
      bool hasMorePages = false;

      if (pagination is Map) {
        final paginationMap = Map<String, dynamic>.from(pagination);

        currentPage = int.tryParse('${paginationMap['current_page']}') ?? page;

        perPage =
            int.tryParse('${paginationMap['per_page']}') ?? colleges.length;

        hasMorePages = paginationMap['has_more_pages'] == true;
      }

      // ==========================================================
      // RETURN
      // ==========================================================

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
    } on FormatException {
      throw CollegeApiException('Invalid data received from server.');
    } catch (_) {
      throw CollegeApiException('Something went wrong while loading colleges.');
    }
  }

  // ============================================================
  // COLLEGE DETAILS
  // ============================================================

  Future<CollegeDetailResponse> getCollegeDetails(String slug) async {
    try {
      // ----------------------------------------------------------
      // DUMMY DATA
      // ----------------------------------------------------------

      if (useDummyData) {
        await Future.delayed(const Duration(milliseconds: 500));

        final data = CollegeDummyData.details[slug];

        if (data == null) {
          throw CollegeApiException('College details not found.');
        }

        return data;
      }

      // ----------------------------------------------------------
      // DETAIL URL
      // ----------------------------------------------------------

      final uri = Uri.parse('$_baseUrl/${Uri.encodeComponent(slug)}');

      // ----------------------------------------------------------
      // API REQUEST
      // ----------------------------------------------------------

      final response = await http
          .get(uri, headers: const {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 20));

      // ----------------------------------------------------------
      // STATUS
      // ----------------------------------------------------------

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw CollegeApiException(
          'Unable to load college details (${response.statusCode})',
        );
      }

      // ----------------------------------------------------------
      // DECODE
      // ----------------------------------------------------------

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

      // ==========================================================
      // COLLEGE
      // ==========================================================

      final college = CollegeModel.fromJson(dataMap);

      // ==========================================================
      // COURSES
      // ==========================================================

      final collegeCourses = <CollegeCourseModel>[];

      final coursesJson = dataMap['college_courses'];

      if (coursesJson is List) {
        for (final item in coursesJson) {
          if (item is Map) {
            try {
              collegeCourses.add(
                CollegeCourseModel.fromJson(Map<String, dynamic>.from(item)),
              );
            } catch (_) {
              // Invalid course skip.
            }
          }
        }
      }

      // ==========================================================
      // FEES
      // ==========================================================

      final fees = <CollegeFeeModel>[];

      final feesJson = dataMap['fees'];

      if (feesJson is List) {
        for (final item in feesJson) {
          if (item is Map) {
            try {
              fees.add(CollegeFeeModel(Map<String, dynamic>.from(item)));
            } catch (_) {
              // Invalid fee skip.
            }
          }
        }
      }

      // ==========================================================
      // SEATS
      // ==========================================================

      final seats = <CollegeSeatModel>[];

      final seatsJson = dataMap['seats'];

      if (seatsJson is List) {
        for (final item in seatsJson) {
          if (item is Map) {
            try {
              seats.add(CollegeSeatModel(Map<String, dynamic>.from(item)));
            } catch (_) {
              // Invalid seat skip.
            }
          }
        }
      }

      // ==========================================================
      // COUNSELLINGS
      // ==========================================================

      final counsellings = <CollegeCounsellingModel>[];

      final counsellingJson = dataMap['counsellings'];

      if (counsellingJson is List) {
        for (final item in counsellingJson) {
          if (item is Map) {
            try {
              counsellings.add(
                CollegeCounsellingModel(Map<String, dynamic>.from(item)),
              );
            } catch (_) {
              // Invalid counselling skip.
            }
          }
        }
      }

      // ==========================================================
      // RETURN
      // ==========================================================

      return CollegeDetailResponse(
        college: college,
        courses: collegeCourses,
        fees: fees,
        seats: seats,
        counsellings: counsellings,
      );
    } on CollegeApiException {
      rethrow;
    } on FormatException {
      throw CollegeApiException('Invalid data received from server.');
    } catch (_) {
      throw CollegeApiException(
        'Something went wrong while loading college details.',
      );
    }
  }
}

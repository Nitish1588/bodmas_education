import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../env.dart';
import '../models/college_fee_model.dart';

class CollegeFeeService {
  static final String _baseUrl = '${Env.baseUrl}/college-fee-calculators';

  static const Map<String, String> _headers = {'Accept': 'application/json'};

  Future<Map<String, dynamic>> fetchFilters() async {
    final uri = Uri.parse('$_baseUrl/college-fees/filters');

    final response = await http.get(uri, headers: _headers);

    if (response.statusCode != 200) {
      throw Exception(
        'Failed to load filters. Status code: ${response.statusCode}',
      );
    }

    final decoded = jsonDecode(response.body);

    if (decoded is! Map<String, dynamic> || decoded['success'] != true) {
      throw Exception('Invalid filters API response');
    }

    final data = decoded['data'];

    if (data is! Map<String, dynamic>) {
      throw Exception('The data object is missing from the filters response');
    }

    return data;
  }

  Future<CollegeFeeResponse> fetchCollegeFees({
    required Map<String, dynamic> filters,
    int page = 1,
    int perPage = 15,
  }) async {
    final query = <String, String>{'page': '$page', 'per_page': '$perPage'};

    // Ensure these query parameter names match the backend API contract.
    for (final entry in filters.entries) {
      final value = entry.value;

      if (value == null || value.toString().trim().isEmpty) {
        continue;
      }

      query[entry.key] = value.toString();
    }

    final uri = Uri.parse(
      '$_baseUrl/college-fees',
    ).replace(queryParameters: query);

    final response = await http.get(uri, headers: _headers);

    if (response.statusCode != 200) {
      throw Exception(
        'Failed to load college fees. Status code: ${response.statusCode}',
      );
    }

    final decoded = jsonDecode(response.body);

    if (decoded is! Map<String, dynamic>) {
      throw Exception('Invalid college fees API response');
    }

    if (decoded['success'] != true) {
      throw Exception(
        decoded['message']?.toString() ??
            'An error occurred while fetching college fees',
      );
    }

    return CollegeFeeResponse.fromJson(decoded);
  }
}



class CollegeFeeResponse {
  final bool success;
  final String message;
  final List<CollegeFeeRecord> data;
  final PaginationMeta meta;

  CollegeFeeResponse({
    required this.success,
    required this.message,
    required this.data,
    required this.meta,
  });

  factory CollegeFeeResponse.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];
    final rawMeta = json['meta'];

    return CollegeFeeResponse(
      success: json['success'] == true,
      message: json['message']?.toString() ?? '',
      data: rawData is List
          ? rawData
          .whereType<Map<String, dynamic>>()
          .map((item) => CollegeFeeRecord.fromJson(item))
          .toList()
          : <CollegeFeeRecord>[],
      meta: rawMeta is Map<String, dynamic>
          ? PaginationMeta.fromJson(rawMeta)
          : PaginationMeta(
        currentPage: 1,
        lastPage: 1,
        total: 0,
        perPage: 15,
      ),
    );
  }
}


class CollegeFeeRecord {
  final int id;
  final Map<String, dynamic> college;
  final Map<String, dynamic> course;
  final Map<String, dynamic> admission;
  final Map<String, dynamic> fees;
  final Map<String, dynamic> stipend;
  final Map<String, dynamic> cost;

  CollegeFeeRecord({
    required this.id,
    required this.college,
    required this.course,
    required this.admission,
    required this.fees,
    required this.stipend,
    required this.cost,
  });

  factory CollegeFeeRecord.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic> mapOf(dynamic value) {
      return value is Map<String, dynamic> ? value : <String, dynamic>{};
    }

    return CollegeFeeRecord(
      id: int.tryParse('${json['id'] ?? 0}') ?? 0,
      college: mapOf(json['college']),
      course: mapOf(json['course']),
      admission: mapOf(json['admission']),
      fees: mapOf(json['fees']),
      stipend: mapOf(json['stipend']),
      cost: mapOf(json['cost_of_education']),
    );
  }

  String get collegeName => college['name']?.toString() ?? 'College';
  String get stateName => college['state']?.toString() ?? '';
  String get cityName => college['city']?.toString() ?? '';
  String get collegeType => college['college_type']?.toString() ?? '';
  String get courseName => course['course_type']?.toString() ?? '';
  String get branchName => course['branch']?.toString() ?? '';
  String get academicYear => course['academic_year']?.toString() ?? '';
  String get quota => admission['quota']?.toString() ?? '';
  String get category => admission['category']?.toString() ?? '';
  String get seatType => admission['seat_type']?.toString() ?? '';
  String get currency => fees['currency']?.toString() ?? 'INR';

  double? get tuitionFee => _number(fees['tuition_fee']);
  double? get hostelFee => _number(fees['hostel_fee']);
  double? get messFee => _number(fees['mess_fee']);
  double? get admissionFee => _number(fees['admission_fee']);

  double? get totalCourseExpenses =>
      _number(cost['total_course_expenses']);

  double? get netCost =>
      _number(cost['net_cost_of_education']);

  double? get scholarshipPercentage {
    final scholarship = cost['scholarship'];
    if (scholarship is Map) {
      return _number(scholarship['percentage']);
    }
    return null;
  }

  static double? _number(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }
}

class PaginationMeta {
  final int currentPage;
  final int perPage;
  final int total;
  final int lastPage;

  PaginationMeta({
    required this.currentPage,
    required this.perPage,
    required this.total,
    required this.lastPage,
  });

  factory PaginationMeta.fromJson(Map<String, dynamic> json) {
    int read(dynamic value, int fallback) =>
        int.tryParse(value?.toString() ?? '') ?? fallback;

    return PaginationMeta(
      currentPage: read(json['current_page'], 1),
      perPage: read(json['per_page'], 15),
      total: read(json['total'], 0),
      lastPage: read(json['last_page'], 1),
    );
  }
}

class CollegeCourseModel {
  final int id;
  final int? collegeId;
  final int? courseId;
  final String? degree;
  final String? duration;
  final String? eligibility;
  final bool status;
  final CourseModel? course;

  CollegeCourseModel({
    required this.id,
    this.collegeId,
    this.courseId,
    this.degree,
    this.duration,
    this.eligibility,
    required this.status,
    this.course,
  });

  factory CollegeCourseModel.fromJson(Map<String, dynamic> json) {
    return CollegeCourseModel(
      id: int.tryParse('${json['id']}') ?? 0,
      collegeId: int.tryParse('${json['college_id']}'),
      courseId: int.tryParse('${json['course_id']}'),
      degree: _string(json['degree']),
      duration: _string(json['duration']),
      eligibility: _string(json['eligibility']),
      status: _bool(json['status']),
      course: json['course'] is Map
          ? CourseModel.fromJson(Map<String, dynamic>.from(json['course']))
          : null,
    );
  }

  static String? _string(dynamic value) {
    if (value == null) return null;

    final valueString = value.toString().trim();

    return valueString.isEmpty ? null : valueString;
  }

  static bool _bool(dynamic value) {
    if (value is bool) return value;

    if (value is int) return value == 1;

    return value.toString().toLowerCase() == 'true';
  }
}

class CourseModel {
  final int id;
  final String? title;
  final String? description;
  final int? duration;

  CourseModel({required this.id, this.title, this.description, this.duration});

  factory CourseModel.fromJson(Map<String, dynamic> json) {
    return CourseModel(
      id: int.tryParse('${json['id']}') ?? 0,
      title: json['title']?.toString(),
      description: json['description']?.toString(),
      duration: int.tryParse('${json['duration']}'),
    );
  }
}

class CollegeFeeModel {
  final Map<String, dynamic> data;

  CollegeFeeModel(this.data);

  String get title {
    return data['title']?.toString() ??
        data['name']?.toString() ??
        data['fee_type']?.toString() ??
        'Fee Details';
  }

  String get amount {
    return data['amount']?.toString() ??
        data['fee']?.toString() ??
        data['fees']?.toString() ??
        '';
  }
}

class CollegeSeatModel {
  final Map<String, dynamic> data;

  CollegeSeatModel(this.data);

  String get title {
    return data['title']?.toString() ??
        data['course']?.toString() ??
        data['degree']?.toString() ??
        'Seat Information';
  }

  String get value {
    return data['seats']?.toString() ??
        data['seat']?.toString() ??
        data['count']?.toString() ??
        '';
  }
}

class CollegeCounsellingModel {
  final Map<String, dynamic> data;

  CollegeCounsellingModel(this.data);

  String get title {
    return data['title']?.toString() ??
        data['name']?.toString() ??
        data['type']?.toString() ??
        'Counselling';
  }

  String get description {
    return data['description']?.toString() ?? data['details']?.toString() ?? '';
  }
}

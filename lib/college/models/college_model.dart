class CollegeModel {
  final int id;
  final int? pageId;
  final String name;
  final String slug;
  final String shortName;
  final String? collegeCode;
  final String? image;
  final String? address;
  final String? city;
  final String? district;
  final String? pincode;
  final String? university;
  final String? counsellingType;
  final String? ownership;
  final String? website;
  final String? email;
  final String? phone;
  final int? establishedYear;
  final String? clinicalFact;
  final String? bondPenalty;
  final int status;
  final int? stateId;
  final String? type;
  final int? courseId;
  final CollegeState? state;

  CollegeModel({
    required this.id,
    this.pageId,
    required this.name,
    required this.slug,
    required this.shortName,
    this.collegeCode,
    this.image,
    this.address,
    this.city,
    this.district,
    this.pincode,
    this.university,
    this.counsellingType,
    this.ownership,
    this.website,
    this.email,
    this.phone,
    this.establishedYear,
    this.clinicalFact,
    this.bondPenalty,
    required this.status,
    this.stateId,
    this.type,
    this.courseId,
    this.state,
  });

  factory CollegeModel.fromJson(Map<String, dynamic> json) {
    return CollegeModel(
      id: _toInt(json['id']) ?? 0,
      pageId: _toInt(json['page_id']),
      name: _toString(json['name']) ?? 'Unknown College',
      slug: _toString(json['slug']) ?? '',
      shortName:
          _toString(json['short_name']) ?? _toString(json['name']) ?? 'College',
      collegeCode: _toString(json['college_code']),
      image: _toString(json['image']),
      address: _toString(json['address']),
      city: _toString(json['city']),
      district: _toString(json['district']),
      pincode: _toString(json['pincode']),
      university: _toString(json['university']),
      counsellingType: _toString(json['counselling_type']),
      ownership: _toString(json['ownership']),
      website: _toString(json['website']),
      email: _toString(json['email']),
      phone: _toString(json['phone']),
      establishedYear: _toInt(json['established_year']),
      clinicalFact: _toString(json['clinical_fact']),
      bondPenalty: _toString(json['bond_penalty']),
      status: _toInt(json['status']) ?? 0,
      stateId: _toInt(json['state_id']),
      type: _toString(json['type']),
      courseId: _toInt(json['course_id']),
      state: json['state'] is Map
          ? CollegeState.fromJson(Map<String, dynamic>.from(json['state']))
          : null,
    );
  }

  String get displayLocation {
    final parts = <String>[
      if (address != null && address!.trim().isNotEmpty) address!,
      if (city != null && city!.trim().isNotEmpty) city!,
      if (district != null && district!.trim().isNotEmpty) district!,
      if (state?.name != null && state!.name!.trim().isNotEmpty) state!.name!,
    ];

    if (parts.isNotEmpty) {
      return parts.join(', ');
    }

    return address ?? 'Location not available';
  }

  String get imageUrl {
    if (image == null || image!.trim().isEmpty) {
      return '';
    }

    if (image!.startsWith('http')) {
      return image!;
    }

    return 'https://bodmaseducation.com/college/$image';
  }

  static String? _toString(dynamic value) {
    if (value == null) return null;

    final result = value.toString().trim();

    if (result.isEmpty || result == 'null') {
      return null;
    }

    return result;
  }

  static int? _toInt(dynamic value) {
    if (value == null) return null;

    if (value is int) return value;

    return int.tryParse(value.toString());
  }
}

class CollegeState {
  final int id;
  final String? name;
  final int? type;

  CollegeState({required this.id, this.name, this.type});

  factory CollegeState.fromJson(Map<String, dynamic> json) {
    return CollegeState(
      id: int.tryParse('${json['id']}') ?? 0,
      name: json['name']?.toString(),
      type: int.tryParse('${json['type']}'),
    );
  }
}

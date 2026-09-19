class CollegeStateFilter {
  final int id;
  final String name;

  const CollegeStateFilter({
    required this.id,
    required this.name,
  });

  factory CollegeStateFilter.fromJson(
      Map<String, dynamic> json,
      ) {
    return CollegeStateFilter(
      id: json['id'] ?? 0,
      name: json['name']?.toString().trim() ?? '',
    );
  }
}

class CollegeCourseFilter {
  final int id;
  final String title;
  final String? description;
  final dynamic duration;

  const CollegeCourseFilter({
    required this.id,
    required this.title,
    this.description,
    this.duration,
  });

  factory CollegeCourseFilter.fromJson(
      Map<String, dynamic> json,
      ) {
    return CollegeCourseFilter(
      id: json['id'] ?? 0,
      title: json['title']?.toString().trim() ?? '',
      description: json['description']?.toString(),
      duration: json['duration'],
    );
  }
}

class CollegeFilterResult {
  final int? stateId;
  final int? courseId;
  final String type;

  const CollegeFilterResult({
    this.stateId,
    this.courseId,
    this.type = 'All',
  });
}
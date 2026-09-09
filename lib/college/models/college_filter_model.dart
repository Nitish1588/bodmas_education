class CollegeFilterModel {
  final int id;
  final String name;

  CollegeFilterModel({required this.id, required this.name});

  factory CollegeFilterModel.fromJson(Map<String, dynamic> json) {
    return CollegeFilterModel(
      id: int.tryParse('${json['id']}') ?? 0,
      name: json['name']?.toString() ?? '',
    );
  }
}

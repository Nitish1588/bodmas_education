class CollegeModel {
  final int id;
  final String name;
  final String shortName;
  final String location;
  final String state;
  final String type;
  final String established;
  final String rating;
  final String students;
  final String description;
  final String about;
  final String admission;
  final String logoColor;

  final List<String> courses;
  final List<String> facilities;
  final List<String> highlights;

  CollegeModel({
    required this.id,
    required this.name,
    required this.shortName,
    required this.location,
    required this.state,
    required this.type,
    required this.established,
    required this.rating,
    required this.students,
    required this.description,
    required this.about,
    required this.admission,
    required this.logoColor,
    required this.courses,
    required this.facilities,
    required this.highlights,
  });
}

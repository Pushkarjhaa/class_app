class StudentModel {
  final String id;
  final String name;
  bool isPresent;

  StudentModel({
    required this.id,
    required this.name,
    this.isPresent = false,
  });
}

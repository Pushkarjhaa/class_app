import 'package:assignment_app/student_model.dart';



class AttendanceRepository {
  Future<List<StudentModel>> fetchStudents({int page = 1}) async {
    await Future.delayed(const Duration(milliseconds: 500));

    // Fake 10 students per page
    return List.generate(
      10,
      (index) => StudentModel(
        id: "S${page}_$index",
        name: "Student ${(page - 1) * 10 + index + 1}",
      ),
    );
  }
}

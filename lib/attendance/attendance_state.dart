import 'package:assignment_app/student_model.dart';

abstract class AttendanceState {}

class AttendanceInitial extends AttendanceState {}

class AttendanceLoading extends AttendanceState {}

class AttendanceLoaded extends AttendanceState {
  final List<StudentModel> students;
  final int presentCount;
  final int absentCount;
  final bool isLoadingMore;

  AttendanceLoaded({
    required this.students,
    required this.presentCount,
    required this.absentCount,
    this.isLoadingMore = false,
  });
}

class AttendanceError extends AttendanceState {
  final String message;
  AttendanceError(this.message);
}

abstract class AttendanceEvent {}

class LoadStudents extends AttendanceEvent {}

class ToggleAttendance extends AttendanceEvent {
  final String studentId;
  ToggleAttendance(this.studentId);
}

class SearchStudent extends AttendanceEvent {
  final String keyword;
  SearchStudent(this.keyword);
}

class LoadMoreStudents extends AttendanceEvent {}

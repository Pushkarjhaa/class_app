import 'package:assignment_app/student_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'attendance_repository.dart';
import 'attendance_event.dart';
import 'attendance_state.dart';

class AttendanceBloc extends Bloc<AttendanceEvent, AttendanceState> {
  final AttendanceRepository repository;

  List<StudentModel> allStudents = [];
  int page = 1;

  AttendanceBloc(this.repository) : super(AttendanceInitial()) {
    on<LoadStudents>(_loadStudents);
    on<ToggleAttendance>(_toggleAttendance);
    on<SearchStudent>(_search);
    on<LoadMoreStudents>(_loadMore);
  }

  Future<void> _loadStudents(
      LoadStudents event, Emitter<AttendanceState> emit) async {
    emit(AttendanceLoading());

    page = 1;
    allStudents = await repository.fetchStudents(page: page);

    _emitLoaded(emit);
  }

  void _toggleAttendance(
      ToggleAttendance event, Emitter<AttendanceState> emit) {
    final index = allStudents.indexWhere((s) => s.id == event.studentId);
    allStudents[index].isPresent = !allStudents[index].isPresent;
    _emitLoaded(emit);
  }

  void _search(SearchStudent event, Emitter<AttendanceState> emit) {
    final result = allStudents
        .where((s) =>
            s.name.toLowerCase().contains(event.keyword.toLowerCase()))
        .toList();

    emit(AttendanceLoaded(
      students: result,
      presentCount: result.where((s) => s.isPresent).length,
      absentCount: result.where((s) => !s.isPresent).length,
    ));
  }

  Future<void> _loadMore(
      LoadMoreStudents event, Emitter<AttendanceState> emit) async {
    emit(AttendanceLoaded(
      students: allStudents,
      presentCount: allStudents.where((s) => s.isPresent).length,
      absentCount: allStudents.where((s) => !s.isPresent).length,
      isLoadingMore: true,
    ));

    page++;
    final newBatch = await repository.fetchStudents(page: page);

    allStudents.addAll(newBatch);

    _emitLoaded(emit);
  }

  void _emitLoaded(Emitter<AttendanceState> emit) {
    emit(AttendanceLoaded(
      students: List.from(allStudents),
      presentCount: allStudents.where((s) => s.isPresent).length,
      absentCount: allStudents.where((s) => !s.isPresent).length,
    ));
  }
}

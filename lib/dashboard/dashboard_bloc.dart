import 'package:flutter_bloc/flutter_bloc.dart';
import 'dashboard_event.dart';
import 'dashboard_state.dart';
import 'dashboard_repository.dart';

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  final DashboardRepository repository;

  DashboardBloc(this.repository) : super(DashboardInitial()) {
    on<LoadDashboardData>(_loadDashboard);
  }

  Future<void> _loadDashboard(
      LoadDashboardData event, Emitter<DashboardState> emit) async {

    emit(DashboardLoading());

    try {
      var data = await repository.fetchDashboardData();

      emit(DashboardLoaded(
        List<String>.from(data["classes"]),
        data["pending"],
        data["sync"],
      ));
    } catch (e) {
      emit(DashboardError("Something went wrong"));
    }
  }
}

abstract class DashboardState {}

class DashboardInitial extends DashboardState {}

class DashboardLoading extends DashboardState {}

class DashboardLoaded extends DashboardState {
  final List<String> classes;
  final int pending;
  final String lastSync;

  DashboardLoaded(this.classes, this.pending, this.lastSync);
}

class DashboardError extends DashboardState {
  final String message;
  DashboardError(this.message);
}

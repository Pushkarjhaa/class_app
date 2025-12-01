abstract class SyncState {}

class SyncInitial extends SyncState {}

class SyncLoading extends SyncState {}

class SyncLoaded extends SyncState {
  final List<Map<String, dynamic>> pending;
  final List<Map<String, dynamic>> failed;
  final List<Map<String, dynamic>> synced;

  SyncLoaded({
    required this.pending,
    required this.failed,
    required this.synced,
  });
}

class SyncError extends SyncState {
  final String message;
  SyncError(this.message);
}

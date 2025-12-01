import 'package:flutter_bloc/flutter_bloc.dart';
import 'sync_repository.dart';
import 'sync_event.dart';
import 'sync_state.dart';

class SyncBloc extends Bloc<SyncEvent, SyncState> {
  final SyncRepository repository;

  List<Map<String, dynamic>> pending = [];
  List<Map<String, dynamic>> failed = [];
  List<Map<String, dynamic>> synced = [];

  SyncBloc(this.repository) : super(SyncInitial()) {
    on<LoadSyncData>(_loadSync);
    on<RetrySync>(_retry);
    on<SyncAll>(_syncAll);
  }

  Future<void> _loadSync(LoadSyncData event, Emitter<SyncState> emit) async {
    emit(SyncLoading());

    try {
      var data = await repository.loadSyncBatches();

      pending = List.from(data["pending"]);
      failed = List.from(data["failed"]);
      synced = List.from(data["synced"]);

      emit(SyncLoaded(
        pending: pending,
        failed: failed,
        synced: synced,
      ));
    } catch (e) {
      emit(SyncError("Unable to load sync data"));
    }
  }

  Future<void> _retry(RetrySync event, Emitter<SyncState> emit) async {
    await repository.retry(event.batchId);

    // Move failed batch to pending
    final item = failed.firstWhere((e) => e["id"] == event.batchId);
    failed.remove(item);
    pending.add(item);

    emit(SyncLoaded(
      pending: pending,
      failed: failed,
      synced: synced,
    ));
  }

  Future<void> _syncAll(SyncAll event, Emitter<SyncState> emit) async {
    emit(SyncLoading());
    await repository.syncAll();

    // All pending + failed → synced
    synced.addAll(pending);
    synced.addAll(failed);

    pending.clear();
    failed.clear();

    emit(SyncLoaded(
      pending: pending,
      failed: failed,
      synced: synced,
    ));
  }
}

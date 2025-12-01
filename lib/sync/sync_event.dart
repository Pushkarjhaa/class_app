abstract class SyncEvent {}

class LoadSyncData extends SyncEvent {}

class RetrySync extends SyncEvent {
  final String batchId;
  RetrySync(this.batchId);
}

class SyncAll extends SyncEvent {}

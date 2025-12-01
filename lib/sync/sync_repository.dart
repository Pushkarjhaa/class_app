class SyncRepository {
  Future<Map<String, dynamic>> loadSyncBatches() async {
    await Future.delayed(const Duration(milliseconds: 500));

    return {
      "pending": [
        {"id": "P1", "title": "Class 1A - 24 Students"},
        {"id": "P2", "title": "Class 3C - 18 Students"},
      ],
      "failed": [
        {"id": "F1", "title": "Class 2B - Sync Failed"},
      ],
      "synced": [
        {"id": "S1", "title": "Class 4D - Synced"},
        {"id": "S2", "title": "Class 5A - Synced"},
      ],
    };
  }

  Future<bool> retry(String id) async {
    await Future.delayed(const Duration(milliseconds: 600));
    return true; // success
  }

  Future<bool> syncAll() async {
    await Future.delayed(const Duration(seconds: 1));
    return true;
  }
}

class DashboardRepository {
  Future<Map<String, dynamic>> fetchDashboardData() async {
    await Future.delayed(const Duration(seconds: 1));

    return {
      "classes": ["Class 1A", "Class 2B", "Class 3C"],
      "pending": 2,
      "sync": "2 hr ago",
    };
  }
}

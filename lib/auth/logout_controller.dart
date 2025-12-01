import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import '../urls.dart';
import 'login_screen.dart';

class LogoutController extends ChangeNotifier {
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;
  set errorMessage(String? value) => _errorMessage = value;

  Future<void> logout() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      if (token == null) {
        _errorMessage = 'No token found. Please login again.';
        _isLoading = false;
        notifyListeners();
        return;
      }

      final response = await http.post(
        Uri.parse(Urls.logoutUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print('Logout API Response: ${response.body}');

      if (response.statusCode == 200) {
        await prefs.remove('auth_token');
        // Navigation should be handled in the UI layer after successful logout
      } else {

        final responseData = jsonDecode(response.body);
        _errorMessage = responseData['message'] ?? 'Logout failed. Please try again.';
      }
    } catch (e) {
      _errorMessage = 'Network error. Please check your connection and try again.';
      print('Logout error: $e');
    }

    _isLoading = false;
    notifyListeners();
  }
}

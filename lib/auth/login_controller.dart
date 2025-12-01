import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../urls.dart';

class LoginController extends ChangeNotifier {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  bool _isLoading = false;
  bool get isLoading => _isLoading;
  
  String? _errorMessage;
  String? get errorMessage => _errorMessage;
  set errorMessage(String? value) => _errorMessage = value;

  String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return 'Please enter a valid email';
    }
    return null;
  }

  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  Future<void> login() async {
    if (formKey.currentState?.validate() ?? false) {
        final response = await http.post(
          Uri.parse('http://auth-1ric.onrender.com/api/auth/login'),
          headers: {
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'email': emailController.text.trim(),
            'password': passwordController.text.trim(),
          }),
        );
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      try {
        final response = await http.post(
          Uri.parse(Urls.loginUrl),
          headers: {
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'email': emailController.text.trim(),
            'password': passwordController.text.trim(),
          }),
        );

        if (response.statusCode == 200) {
          print('Login successful! Response: ${response.body}');
          final responseData = jsonDecode(response.body);
          final token = responseData['token'];

          if (token != null) {
            final prefs = await SharedPreferences.getInstance();
            await prefs.setString('auth_token', token);

            _errorMessage = 'SUCCESS_LOGIN';

          } else {
            _errorMessage = 'Login failed. No token received.';
            print('Response body: ${response.body}');
          }
        } else if (response.statusCode == 307) {
          _errorMessage = 'Connection redirected. Please check API configuration.';
          print('Redirect response - Render.com may require HTTPS');
        } else {
          print('Login failed with status: ${response.statusCode}');
          print('Response body: ${response.body}');
          try {
            final responseData = jsonDecode(response.body);
            _errorMessage = responseData['message'] ?? 'Login failed. Please try again.';
          } catch (e) {
            _errorMessage = 'Login failed. Server returned invalid response.';
            print('JSON decode error: $e');
          }
        }
      } catch (e) {
        _errorMessage = 'Network error. Please check your connection and try again.';
        print('Login error: $e');
        print('Response status: ${response.statusCode}');
        print('Response body: ${response.body}');
      }

      _isLoading = false;
      notifyListeners();
    }
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}
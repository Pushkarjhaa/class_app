import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../urls.dart';

class SignupController extends ChangeNotifier {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;
  set errorMessage(String? value) => _errorMessage = value;

  bool _isSuccess = false;
  bool get isSuccess => _isSuccess;

  String? validateName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Name is required';
    }
    if (value.length < 2) {
      return 'Name must be at least 2 characters';
    }
    return null;
  }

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

  void resetSuccess() {
    _isSuccess = false;
    notifyListeners();
  }

  Future<void> signup() async {
    if (formKey.currentState?.validate() ?? false) {
      _isLoading = true;
      _errorMessage = null;
      _isSuccess = false;
      notifyListeners();

      try {
        final response = await http.post(
          Uri.parse(Urls.signupUrl),
          headers: {
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'name': nameController.text.trim(),
            'email': emailController.text.trim(),
            'password': passwordController.text.trim(),
          }),
        );

        if (response.statusCode == 200 || response.statusCode == 201) {
          print('Signup successful!');
          _isSuccess = true;
          _errorMessage = null;
        } else {
          final responseData = jsonDecode(response.body);
          _errorMessage = responseData['message'] ?? 'Signup failed. Please try again.';
          _isSuccess = false;
        }
      } catch (e) {
        _errorMessage = 'Network error. Please check your connection and try again.';
        _isSuccess = false;
        print('Signup error: $e');
      }

      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'auth_event.dart';
import 'auth_state.dart';
import '../urls.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(AuthInitial());

  Future<void> login(String email, String password) async {
    emit(AuthLoading());

    try {
      final response = await http.post(
        Uri.parse(Urls.loginUrl),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'email': email.trim(),
          'password': password.trim(),
        }),
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        final token = responseData['token'];

        if (token != null) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('auth_token', token);

          emit(AuthSuccess(token: token));
        } else {
          emit(AuthError('Login failed. No token received.'));
        }
      } else if (response.statusCode == 307) {
        emit(AuthError('Connection redirected. Please check API configuration.'));
      } else {
        try {
          final responseData = jsonDecode(response.body);
          emit(AuthError(responseData['message'] ?? 'Login failed. Please try again.'));
        } catch (e) {
          emit(AuthError('Login failed. Server returned invalid response.'));
        }
      }
    } catch (e) {
      emit(AuthError('Network error. Please check your connection and try again.'));
    }
  }

  Future<void> signup(String name, String email, String password) async {
    emit(AuthLoading());

    try {
      final response = await http.post(
        Uri.parse(Urls.signupUrl),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'name': name.trim(),
          'email': email.trim(),
          'password': password.trim(),
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        emit(AuthSuccess());
      } else {
        final responseData = jsonDecode(response.body);
        emit(AuthError(responseData['message'] ?? 'Signup failed. Please try again.'));
      }
    } catch (e) {
      emit(AuthError('Network error. Please check your connection and try again.'));
    }
  }

  Future<void> logout() async {
    emit(AuthLoading());

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      if (token == null) {
        emit(AuthError('No token found. Please login again.'));
        return;
      }

      final response = await http.post(
        Uri.parse(Urls.logoutUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        await prefs.remove('auth_token');
        emit(AuthLogout());
      } else {
        final responseData = jsonDecode(response.body);
        emit(AuthError(responseData['message'] ?? 'Logout failed. Please try again.'));
      }
    } catch (e) {
      emit(AuthError('Network error. Please check your connection and try again.'));
    }
  }

  void reset() {
    emit(AuthInitial());
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }
}
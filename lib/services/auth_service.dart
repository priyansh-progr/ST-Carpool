import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/api_constants.dart';

class AuthService {
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      print("========== LOGIN API ==========");
      print(ApiConstants.login);
      print("EMAIL : $email");

      final response = await http
          .post(
            Uri.parse(ApiConstants.login),
            headers: {
              "Content-Type": "application/json",
            },
            body: jsonEncode({
              "email": email,
              "password": password,
            }),
          )
          .timeout(const Duration(seconds: 10));

      print("STATUS : ${response.statusCode}");
      print("BODY : ${response.body}");

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final prefs = await SharedPreferences.getInstance();

        await prefs.setString("access_token", data["access_token"]);
        await prefs.setString("refresh_token", data["refresh_token"]);
        await prefs.setInt("user_id", data["user_id"]);
        await prefs.setString("email", data["email"]);
        await prefs.setString("first_name", data["first_name"] ?? "");
        await prefs.setString("last_name", data["last_name"] ?? "");

        return {
          "success": true,
          "data": data,
        };
      }

      return {
        "success": false,
        "message": data["detail"] ?? "Login failed",
      };
    } on TimeoutException {
      print("LOGIN TIMEOUT");

      return {
        "success": false,
        "message": "Request timed out. Please try again.",
      };
    } catch (e) {
      print("LOGIN ERROR : $e");

      return {
        "success": false,
        "message": e.toString(),
      };
    }
  }
}

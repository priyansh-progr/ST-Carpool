import 'package:flutter/material.dart';
import 'complete_profile_screen.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class SetPasswordScreen extends StatefulWidget {
  final String email;

  const SetPasswordScreen({
    super.key,
    required this.email,
  });

  @override
  State<SetPasswordScreen> createState() => _SetPasswordScreenState();
}

class _SetPasswordScreenState extends State<SetPasswordScreen> {
  final confirmPasswordController = TextEditingController();
  final passwordController = TextEditingController();
  static const String baseUrl = "https://carpool-backend-uwvg.onrender.com";
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  String? passwordError;

  String? confirmPasswordError;

  @override
  void dispose() {
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handlePasswordSubmit() async {
    if (passwordController.text.isEmpty ||
        confirmPasswordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Please enter and confirm your password",
          ),
        ),
      );
      return;
    }

    if (passwordController.text != confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Passwords do not match",
          ),
        ),
      );
      return;
    }
    print("SET PASSWORD API CALLED");
    final response = await http.post(
      Uri.parse("$baseUrl/auth/set-password"),
      headers: {
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "email": widget.email,
        "password": passwordController.text,
      }),
    );
    print(response.statusCode);
    print(response.body);

    if (response.statusCode == 200) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => CompleteProfileScreen(
            email: widget.email,
          ),
        ),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF03234B)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Set Password",
                  style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF03234B)),
                ),
                const SizedBox(height: 10),
                const Text(
                    "Secure your ST Carpool account with a strong password",
                    style: TextStyle(color: Colors.grey)),
                const SizedBox(height: 40),
                TextField(
                  controller: passwordController,
                  obscureText: _obscurePassword,
                  onChanged: (value) {
                    setState(() {
                      passwordError = value.length < 6
                          ? "Password must be at least 6 characters"
                          : null;
                    });
                  },
                  decoration: InputDecoration(
                    hintText: "New Password",
                    errorText: passwordError,
                    prefixIcon: const Icon(
                      Icons.lock_outline,
                      color: Color(0xFF03234B),
                    ),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off
                            : Icons.visibility,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      },
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: Color(0xFF03234B),
                        width: 1.5,
                      ),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: confirmPasswordController,
                  obscureText: _obscureConfirmPassword,
                  onChanged: (value) {
                    setState(() {
                      confirmPasswordError = value != passwordController.text
                          ? "Passwords do not match"
                          : null;
                    });
                  },
                  decoration: InputDecoration(
                    hintText: "Confirm Password",
                    errorText: confirmPasswordError,
                    prefixIcon: const Icon(
                      Icons.lock_clock_outlined,
                      color: Color(0xFF03234B),
                    ),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscureConfirmPassword
                            ? Icons.visibility_off
                            : Icons.visibility,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscureConfirmPassword = !_obscureConfirmPassword;
                        });
                      },
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: Color(0xFF03234B),
                        width: 1.5,
                      ),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                const SizedBox(height: 35),
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: _handlePasswordSubmit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF03234B),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      "Save & Continue",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:panen_uang_app/components/dialog/custom_alert_dialog.dart';
import 'package:panen_uang_app/components/button/custom_button.dart';
import 'package:panen_uang_app/components/custom_description.dart';
import 'package:panen_uang_app/components/form/custom_login_form.dart';
import 'package:panen_uang_app/helpers/auth/database_helper.dart';
import 'package:panen_uang_app/helpers/auth/role_check.dart';
import 'package:panen_uang_app/providers/user_provider.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  // @override
  // void initState() {
  //   super.initState();
  //   _checkLoginStatus();
  // }

  // Future<void> _checkLoginStatus() async {
  //   SharedPreferences prefs = await SharedPreferences.getInstance();
  //   final token = prefs.getString('access_token');
  //   final userId = prefs.getString('user_id');
  //   final referenceId = prefs.getString('reference_id');
  //   final username = prefs.getString('username');
  //   final role = prefs.getString('role');
  //   final name = prefs.getString('name');

  //   if (token != null && userId != null && referenceId != null) {
  //     // Token exists: auto login
  //     if (context.mounted) {
  //       Provider.of<UserProvider>(context, listen: false).loginUser(
  //           userId, referenceId, username ?? '', role ?? '', name ?? '', token);
  //       Navigator.pushReplacementNamed(context, '/dashboard');
  //     }
  //   }
  // }

  Future<void> _login(BuildContext context) async {
    final String username = _usernameController.text;
    final String password = _passwordController.text;
    String url = '${dotenv.env['API_URL']}/login';

    setState(() {
      _isLoading = true;
    });

    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'email': username, 'password': password}),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);

        if (responseData['access_token'] != null) {
          final String id = responseData['user_id'].toString();
          final String referenceId = responseData['referensi_id'].toString();
          final String token = responseData['access_token'];
          final String role = responseData['kategori'] ?? '';
          final String name = responseData['name'] ?? '';

          await DatabaseHelper.instance.insertUserData(responseData);
          await RoleService().fetchRole();
          SharedPreferences prefs = await SharedPreferences.getInstance();
          await prefs.setString('access_token', token);

          if (context.mounted) {
            Provider.of<UserProvider>(context, listen: false)
                .loginUser(id, referenceId, username, role, name, token);
            Navigator.pushReplacementNamed(context, '/dashboard');
            _usernameController.clear();
            _passwordController.clear();
          }
        } else {
          if (context.mounted) {
            _showErrorDialog(context, 'Login failed');
          }
        }
      } else {
        if (context.mounted) {
          _showErrorDialog(context, 'Invalid username or password');
        }
      }
    } catch (e) {
      if (context.mounted) {
        _showErrorDialog(context, 'An error occurred');
      }
      throw Exception(e);
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showErrorDialog(BuildContext context, String message) {
    if (context.mounted) {
      showDialog(
          context: context,
          builder: (context) =>
              CustomAlertDialog(title: 'Error', message: message));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                Image.asset(
                  'assets/images/login_logo.png',
                  height: 100,
                  width: 100,
                  fit: BoxFit.contain,
                ),
                CustomDescription(
                  text: 'Masukkan username dan password untuk memulai aplikasi',
                  color: Colors.grey[600],
                  textAlign: TextAlign.center,
                  fontSize: 14,
                ),
                const SizedBox(height: 30),
                CustomLoginForm(
                  hintText: 'Username',
                  controller: _usernameController,
                ),
                const SizedBox(height: 30),
                CustomLoginForm(
                  hintText: 'Password',
                  controller: _passwordController,
                  isPassword: true,
                ),
                const SizedBox(height: 30),
                CustomButton(
                  label: 'LOG IN',
                  isLoading: _isLoading,
                  onPressed: () {
                    if (!_isLoading && _formKey.currentState!.validate()) {
                      _login(context);
                    }
                  },
                ),
                const SizedBox(height: 30),
                const CustomDescription(
                  text: 'v1.2.26',
                  color: Colors.grey,
                  textAlign: TextAlign.center,
                  fontSize: 12,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:panen_uang_app/providers/user_provider.dart';
import 'package:panen_uang_app/screens/auth/login.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthCheck extends StatefulWidget {
  const AuthCheck({super.key});

  @override
  State<AuthCheck> createState() => _AuthCheckState();
}

class _AuthCheckState extends State<AuthCheck> {
  bool _isAuthenticated = false;

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('access_token');

    if (token != null) {
      if (isTokenExpired(token)) {
        // ignore: use_build_context_synchronously
        await Provider.of<UserProvider>(context, listen: false).logoutUser();
        if (mounted) {
          setState(() {
            _isAuthenticated = false;
          });
        }
      } else {
        // ignore: use_build_context_synchronously
        if (mounted) {
          Provider.of<UserProvider>(context, listen: false).setToken(token);
          setState(() {
            _isAuthenticated = true;
          });
        }
      }
    } else {
      if (mounted) {
        setState(() {
          _isAuthenticated = false;
        });
      }
    }
  }

  bool isTokenExpired(String token) {
    try {
      return JwtDecoder.isExpired(token);
    } catch (e) {
      throw Exception('Decoding Error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isAuthenticated) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacementNamed(context, '/dashboard');
      });
      return const SizedBox.shrink();
    } else {
      return const LoginScreen();
    }
  }
}

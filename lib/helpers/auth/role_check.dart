import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:panen_uang_app/helpers/auth/database_helper.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RoleService {
  RoleService();

  Future<List<dynamic>> fetchRole() async {
    try {
      // final prefs = await SharedPreferences.getInstance();
      String? token = await DatabaseHelper.instance.getAccessToken();

      final url = Uri.parse('${dotenv.env['API_URL']}/user-role');
      final response = await http.get(url, headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      });
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        List<dynamic> roles = data['role'] ?? [];
        await DatabaseHelper.instance.insertRoles(roles);
        return roles;
      } else {
        throw Exception('Failed to fetch roles: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching roles: $e');
    }
  }
}

class RoleCheck {
  List<dynamic> roles = [];

  RoleCheck();

  Future<void> loadRoles() async {
    roles = await DatabaseHelper.instance.getRoles();
  }

  /// Checks if a specific action is allowed for a given subName
  bool checkRole(String subName, String action) {
    try {
      // Iterate through all roles and their sub-items
      // ignore: prefer_typing_uninitialized_variables
      var sub;

      sub = roles
          .expand((role) => role['sub'] as List<dynamic>? ?? [])
          .firstWhere(
            (subItem) => subItem['name'] == subName,
            orElse: () => null,
          );

      sub ??= roles
          .expand((role) => role['sub'] as List<dynamic>? ?? [])
          .firstWhere(
            (subItem) => subItem['url'] == subName,
            orElse: () => null,
          );

      // Validate and check if the action exists and is allowed
      if (sub != null) {
        final actions = sub['actions'] as Map<String, dynamic>? ?? {};
        return actions[action] == true;
      }

      return false;
    } catch (e) {
      throw Exception('Error checking role: $e');
    }
  }
}

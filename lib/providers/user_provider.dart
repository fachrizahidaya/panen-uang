import 'package:flutter/material.dart';
import 'package:panen_uang_app/helpers/auth/database_helper.dart';
import 'package:panen_uang_app/models/master-data/user.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserProvider with ChangeNotifier {
  User? _user;
  String? _token;

  User? get user => _user;
  String? get token => _token;
  bool get isAuthenticated => _user != null;

  UserProvider() {
    loadUserFromPrefs();
  }

  Future<void> loadUserFromPrefs() async {
    // final userData = await DatabaseHelper.instance.getUserData();
    // final roles = await DatabaseHelper.instance.getRoles();

    SharedPreferences prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('access_token');

    if (_token != null) {
      String? id = prefs.getString('id');
      String? referenceId = prefs.getString('referenceId');
      String? name = prefs.getString('name');
      String? username = prefs.getString('username');
      String? role = prefs.getString('role');

      if (name != null && username != null && role != null) {
        _user = User(
            id: id!,
            referenceId: referenceId!,
            username: username,
            role: role,
            name: name,
            token: token!);
      }
      notifyListeners();
    }
  }

  void loginUser(String id, String referenceId, String username, String role,
      String name, String token) async {
    _user = User(
        id: id,
        referenceId: referenceId,
        username: username,
        role: role,
        name: name,
        token: token);
    _token = token;

    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('id', id);
    await prefs.setString('referenceId', referenceId);
    await prefs.setString('access_token', token);
    await prefs.setString('username', username);
    await prefs.setString('name', name);
    await prefs.setString('role', role);

    // await DatabaseHelper.instance.insertUserData({
    //   'user_id': id,
    //   'referensi_id': referenceId,
    //   'access_token': token,
    //   'kategori': role, // or another key depending on your logic
    //   'name': name,
    //   'email': username,
    // });

    // await DatabaseHelper.instance.insertRoles([role]);

    notifyListeners();
  }

  void setToken(String token) {
    _token = token;
    notifyListeners();
  }

  Future<void> logoutUser() async {
    _user = null;
    _token = null;

    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove('id');
    await prefs.remove('referenceId');
    await prefs.remove('access_token');
    await prefs.remove('username');
    await prefs.remove('name');
    await prefs.remove('role');

    // await DatabaseHelper.instance.clearUserData();
    // await DatabaseHelper.instance.clearRoles();

    notifyListeners();
  }
}

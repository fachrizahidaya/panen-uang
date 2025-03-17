import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class LastActivity {
  final int? id;
  final DateTime? date;
  final int? userId;
  final String? user;
  final String? description;

  LastActivity({this.id, this.date, this.userId, this.user, this.description});

  factory LastActivity.fromJson(Map<String, dynamic> json) {
    return LastActivity(
      id: json['id'] as int?,
      userId: json['causer_id'] as int?,
      user: json['user']['name'] as String,
      date: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
      description: json['description'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'causer_id': userId,
      'user': user,
      'created_at': date,
      'description': description
    };
  }
}

class LastActivityService extends ChangeNotifier {
  final String baseUrl =
      '${dotenv.env['API_URL']}/dashboard/aktivitas-terakhir';

  final bool _isLoading = false;
  final List<LastActivity> _last = [];
  List<dynamic> _dataList = [];

  bool get isLoading => _isLoading;
  List<LastActivity> get last => _last;
  List<dynamic> get dataList => _dataList;

  Future<void> getDataList(Map<String, dynamic> params) async {
    final url = Uri.parse(baseUrl).replace(queryParameters: params);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    String token = prefs.getString('access_token').toString();

    try {
      _dataList.clear();
      notifyListeners();

      final response = await http.get(url, headers: {
        'Authorization': 'Bearer $token',
      });

      final responseData = jsonDecode(response.body);
      switch (response.statusCode) {
        case 200:
          if (responseData['data'] != null) {
            _dataList = responseData['data'];
          }
          notifyListeners();
          break;
        default:
          throw responseData['message'];
      }
    } catch (e) {
      rethrow;
    }
  }
}

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class DankopasgatCategory {
  final int? value;
  final String? label;

  DankopasgatCategory({this.value, this.label});

  factory DankopasgatCategory.fromJson(Map<String, dynamic> json) {
    return DankopasgatCategory(
        value: json['value'] as int?, label: json['label'] ?? '');
  }

  Map<String, dynamic> toJson() {
    return {'value': value, 'label': label};
  }
}

class DankopasgatCategoryService extends ChangeNotifier {
  final String baseUrl = '${dotenv.env['API_URL']}/dankopasgat/option';

  bool _isLoading = false;
  bool _hasMoreData = true;
  final List<DankopasgatCategory> _dankopasgatCategories = [];

  bool get isLoading => _isLoading;
  bool get hasMoreData => _hasMoreData;
  List<DankopasgatCategory> get dankopasgatCategories => _dankopasgatCategories;

  Future<void> fetchDankopasgatCategories(
      {bool isInitialLoad = false, String searchQuery = ''}) async {
    if (_isLoading || (!_hasMoreData && !isInitialLoad)) return;

    if (isInitialLoad) {
      _hasMoreData = true;
      _dankopasgatCategories.clear();
    }

    _isLoading = true;
    notifyListeners();

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('access_token');

      final response = await http.get(Uri.parse(baseUrl), headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json'
      });

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);

        final List<dynamic> dataList = responseData['data'];

        List<DankopasgatCategory> newDankopasgatCategories =
            dataList.map((item) => DankopasgatCategory.fromJson(item)).toList();

        _dankopasgatCategories.addAll(newDankopasgatCategories);
      } else {
        throw Exception('Failed to load dankopasgat');
      }
    } catch (e) {
      throw Exception("Error fetching dankopasgat: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}

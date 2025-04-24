import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class AreaCategory {
  final int? value;
  final String? label;

  AreaCategory({this.value, this.label});

  factory AreaCategory.fromJson(Map<String, dynamic> json) {
    return AreaCategory(
        value: json['value'] as int?, label: json['label'] ?? '');
  }

  Map<String, dynamic> toJson() {
    return {'value': value, 'label': label};
  }
}

class AreaCategoryService extends ChangeNotifier {
  final String baseUrl = '${dotenv.env['API_URL']}/wilayah/option';

  bool _isLoading = false;
  bool _hasMoreData = true;
  final List<AreaCategory> _areaCategories = [];

  bool get isLoading => _isLoading;
  bool get hasMoreData => _hasMoreData;
  List<AreaCategory> get areaCategories => _areaCategories;

  Future<void> fetchAreaCategories(
      {bool isInitialLoad = false, String searchQuery = ''}) async {
    if (_isLoading || (!_hasMoreData && !isInitialLoad)) return;

    if (isInitialLoad) {
      _hasMoreData = true;
      _areaCategories.clear();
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

        List<AreaCategory> newAreaCategories =
            dataList.map((item) => AreaCategory.fromJson(item)).toList();

        _areaCategories.addAll(newAreaCategories);
      } else {
        throw Exception('Failed to load areas');
      }
    } catch (e) {
      throw Exception("Error fetching area: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class KopasgatCategory {
  final int? value;
  final String? label;

  KopasgatCategory({this.value, this.label});

  factory KopasgatCategory.fromJson(Map<String, dynamic> json) {
    return KopasgatCategory(
        value: json['value'] as int?, label: json['label'] ?? '');
  }

  Map<String, dynamic> toJson() {
    return {'value': value, 'label': label};
  }
}

class KopasgatCategoryService extends ChangeNotifier {
  final String baseUrl = '${dotenv.env['API_URL']}/kopasgat/option';

  bool _isLoading = false;
  bool _hasMoreData = true;
  final List<KopasgatCategory> _kopasgatCategories = [];

  bool get isLoading => _isLoading;
  bool get hasMoreData => _hasMoreData;
  List<KopasgatCategory> get kopasgatCategories => _kopasgatCategories;

  Future<void> fetchKopasgatCategories(
      {bool isInitialLoad = false, String searchQuery = ''}) async {
    if (_isLoading || (!_hasMoreData && !isInitialLoad)) return;

    if (isInitialLoad) {
      _hasMoreData = true;
      _kopasgatCategories.clear();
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

        List<KopasgatCategory> newKopasgatCategories =
            dataList.map((item) => KopasgatCategory.fromJson(item)).toList();

        _kopasgatCategories.addAll(newKopasgatCategories);
      } else {
        throw Exception('Failed to load kopasgat');
      }
    } catch (e) {
      throw Exception("Error fetching kopasgat: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}

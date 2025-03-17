import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class WarehouseCategory {
  final int? value;
  final String? label;

  WarehouseCategory({this.value, this.label});

  factory WarehouseCategory.fromJson(Map<String, dynamic> json) {
    return WarehouseCategory(
        value: json['value'] as int?, label: json['label'] ?? '');
  }

  Map<String, dynamic> toJson() {
    return {'value': value, 'label': label};
  }
}

class WarehouseCategoryService extends ChangeNotifier {
  final String baseUrl = '${dotenv.env['API_URL']}/kategori-gudang/option';

  bool _isLoading = false;
  bool _hasMoreData = true;
  // int _currentPage = 1;
  final int _itemsPerPage = 20;
  final List<WarehouseCategory> _warehouseCategories = [];

  bool get isLoading => _isLoading;
  bool get hasMoreData => _hasMoreData;
  List<WarehouseCategory> get warehouseCategories => _warehouseCategories;

  Future<void> fetchWarehouseCategories(
      {bool isInitialLoad = false, String searchQuery = ''}) async {
    if (_isLoading || (!_hasMoreData && !isInitialLoad)) return;

    if (isInitialLoad) {
      // _currentPage = 1;
      _hasMoreData = true;
      _warehouseCategories.clear();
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

        List<WarehouseCategory> newWarehouseCategories =
            dataList.map((item) => WarehouseCategory.fromJson(item)).toList();

        if (newWarehouseCategories.length < _itemsPerPage) {
          _warehouseCategories.addAll(newWarehouseCategories);
          // _currentPage++;
        }
      } else {
        throw Exception('Failed to load categories');
      }
    } catch (e) {
      throw Exception("Error fetching category: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}

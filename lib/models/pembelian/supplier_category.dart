import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class SupplierCategory {
  final int? id;
  final String? name;
  final int? isActive;

  SupplierCategory({this.id, this.name, this.isActive});

  factory SupplierCategory.fromJson(Map<String, dynamic> json) {
    return SupplierCategory(
        id: json['id'] as int?,
        name: json['nama'] ?? '',
        isActive: (json['aktif'] as int?) ?? 0);
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'nama': name, 'aktif': isActive};
  }
}

class SupplierCategoryService extends ChangeNotifier {
  final String baseUrl = '${dotenv.env['API_URL']}/kategori-pemasok';

  bool _isLoading = false;
  bool _hasMoreData = true;
  int _currentPage = 1;
  final int _itemsPerPage = 20;
  final List<SupplierCategory> _supplierCategories = [];

  bool get isLoading => _isLoading;
  bool get hasMoreData => _hasMoreData;
  List<SupplierCategory> get supplierCategories => _supplierCategories;

  Future<void> fetchSupplierCategories(
      {bool isInitialLoad = false, String searchQuery = ''}) async {
    if (_isLoading || (!_hasMoreData && !isInitialLoad)) return;

    if (isInitialLoad) {
      _currentPage = 1;
      _hasMoreData = true;
      _supplierCategories.clear();
    }

    _isLoading = true;
    notifyListeners();

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('access_token');

      final response = await http.get(
          Uri.parse('$baseUrl?page=$_currentPage&search=$searchQuery'),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json'
          });

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);

        final List<dynamic> dataList = responseData['data']['data'];

        List<SupplierCategory> newSupplierCategories =
            dataList.map((item) => SupplierCategory.fromJson(item)).toList();

        if (newSupplierCategories.length < _itemsPerPage) {
          _hasMoreData = false;
        }
        _supplierCategories.addAll(newSupplierCategories);
        _currentPage++;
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

  Future<void> refetchSupplierCategories() async {
    _hasMoreData = true;
    await fetchSupplierCategories(isInitialLoad: true);
  }

  Future<void> addSupplierCategory(
      SupplierCategory newCategory, ValueNotifier<bool> isLoading) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('access_token');

      final response = await http.post(Uri.parse(baseUrl),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json'
          },
          body: jsonEncode(newCategory.toJson()));

      if (response.statusCode == 200) {
        await refetchSupplierCategories();
        notifyListeners();

        final responseData = jsonDecode(response.body);
        return responseData['message'];
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to add category');
      }
    } catch (e) {
      throw Exception('Error adding category: $e');
    }
  }

  Future<void> updateSupplierCategory(
      int? id,
      SupplierCategory updatedSupplierCategory,
      ValueNotifier<bool> isLoading) async {
    if (id == null) {
      throw Exception('Attempt error');
    }

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('access_token');

      final response = await http.patch(
        Uri.parse('$baseUrl/$id'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(updatedSupplierCategory.toJson()),
      );

      if (response.statusCode == 200) {
        await refetchSupplierCategories();
        notifyListeners();

        final responseData = jsonDecode(response.body);
        return responseData['message'];
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to update category');
      }
    } catch (e) {
      throw Exception("Error updating category: $e");
    }
  }

  Future<void> deleteSupplierCategory(
      int? id, ValueNotifier<bool> isLoading) async {
    if (id == null) {
      throw Exception('Attempt error');
    }

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('access_token');

      final response = await http.delete(
        Uri.parse('$baseUrl/$id'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        await refetchSupplierCategories();
        notifyListeners();

        final responseData = jsonDecode(response.body);
        return responseData['message'];
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to delete category');
      }
    } catch (e) {
      throw Exception("Error deleting category: $e");
    }
  }
}

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class Category {
  final int? id;
  final String? name;
  final int? isActive;

  Category({this.id, this.name, this.isActive});

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
        id: json['id'] as int?,
        name: json['nama'] ?? '',
        isActive: (json['aktif'] as int?) ?? 0);
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'nama': name, 'aktif': isActive};
  }
}

class CategoryService extends ChangeNotifier {
  final String baseUrl = '${dotenv.env['API_URL']}/kategori-barang';

  bool _isLoading = false;
  bool _hasMoreData = true;
  int _currentPage = 1;
  final int _itemsPerPage = 20;
  final List<Category> _categories = [];
  final List<dynamic> _listOption = [];

  bool get isLoading => _isLoading;
  bool get hasMoreData => _hasMoreData;
  List<Category> get categories => _categories;
  List<dynamic> get listOption => _listOption;

  Future<void> fetchCategories(
      {bool isInitialLoad = false, String searchQuery = ''}) async {
    if (_isLoading || (!_hasMoreData && !isInitialLoad)) return;

    if (isInitialLoad) {
      _currentPage = 1;
      _hasMoreData = true;
      _categories.clear();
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

        List<Category> newCategories =
            dataList.map((item) => Category.fromJson(item)).toList();

        if (newCategories.length < _itemsPerPage) {
          _hasMoreData = false;
        }
        _categories.addAll(newCategories);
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

  Future<void> fetchOption(
      {bool isInitialLoad = false, String searchQuery = ''}) async {
    if (_isLoading || (!_hasMoreData && !isInitialLoad)) return;

    if (isInitialLoad) {
      _listOption.clear();
    }

    _isLoading = true;
    notifyListeners();

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('access_token');

      final response = await http.get(Uri.parse('$baseUrl/option'), headers: {
        'Authorization': 'Bearer $token',
      });

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        _listOption.addAll(responseData['data']);
      } else {
        throw Exception('Failed to load category');
      }
    } catch (e) {
      throw Exception("Error fetching category option: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refetchCategories() async {
    _hasMoreData = true;
    await fetchCategories(isInitialLoad: true);
  }

  Future<void> addCategory(
      Category newCategory, ValueNotifier<bool> isLoading) async {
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
        await refetchCategories();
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

  Future<void> updateCategory(
      int? id, Category updatedCategory, ValueNotifier<bool> isLoading) async {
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
        body: jsonEncode(updatedCategory.toJson()),
      );

      if (response.statusCode == 200) {
        await refetchCategories();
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

  Future<void> deleteCategory(int? id, ValueNotifier<bool> isLoading) async {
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
        await refetchCategories();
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

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class Warehouse {
  final int? id;
  final String? name;
  final String? category;
  final String? user;
  final int? categoryId;
  final int? userId;

  Warehouse(
      {this.id,
      this.name,
      this.category,
      this.user,
      this.categoryId,
      this.userId});

  factory Warehouse.fromJson(Map<String, dynamic> json) {
    return Warehouse(
        id: json['id'] as int?,
        name: json['nama'] ?? '',
        categoryId: json['kategori_gudang_id'] is int
            ? json['kategori_gudang_id'] as int
            : int.tryParse(json['kategori_gudang_id']?.toString() ?? ''),
        category: json['kategori_gudang'] != null
            ? json['kategori_gudang']['nama'] as String?
            : null,
        userId: json['gudang_user'][0]['user_id'] is int
            ? json['gudang_user'][0]['user_id'] as int
            : int.tryParse(json['gudang_user'][0]['user_id']?.toString() ?? ''),
        user: json['gudang_user'][0] != null
            ? json['gudang_user'][0]['user']['name'] as String?
            : null);
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama': name,
      'kategori_gudang_id': categoryId,
      'kategori_gudang': category,
      'gudang_user': user,
    };
  }
}

class WarehouseService extends ChangeNotifier {
  final String baseUrl = '${dotenv.env['API_URL']}/gudang';

  bool _isLoading = false;
  bool _hasMoreData = true;
  int _currentPage = 1;
  final int _itemsPerPage = 20;
  final List<Warehouse> _warehouses = [];
  final List<dynamic> _listOption = [];
  final List<dynamic> _listOptionPusat = [];
  List<dynamic> _dataListOption = [];

  bool get isLoading => _isLoading;
  bool get hasMoreData => _hasMoreData;
  List<Warehouse> get warehouses => _warehouses;
  List<dynamic> get listOption => _listOption;
  List<dynamic> get listOptionPusat => _listOptionPusat;
  List<dynamic> get dataListOption => _dataListOption;

  Future<void> fetchWarehouses(
      {bool isInitialLoad = false,
      String searchQuery = '',
      int? warehouseCategoryId}) async {
    if (_isLoading || (!_hasMoreData && !isInitialLoad)) return;

    if (isInitialLoad) {
      _currentPage = 1;
      _hasMoreData = true;
      _warehouses.clear();
    }

    _isLoading = true;
    notifyListeners();

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('access_token');

      String url = '$baseUrl?page=$_currentPage&search=$searchQuery&';
      if (warehouseCategoryId != null) {
        url += 'kategori_gudang_id=$warehouseCategoryId';
      }
      final response = await http.get(Uri.parse(url), headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json'
      });

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        final List<dynamic> dataList = responseData['data']['data'];

        List<Warehouse> newWarehouses =
            dataList.map((item) => Warehouse.fromJson(item)).toList();

        if (newWarehouses.length < _itemsPerPage) {
          _hasMoreData = false;
        }
        _warehouses.addAll(newWarehouses);
        _currentPage++;
      } else {
        throw Exception('Failed to load warehouse');
      }
    } catch (e) {
      throw Exception("Error fetching warehouse: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refetchWarehouses() async {
    _hasMoreData = true;
    await fetchWarehouses(isInitialLoad: true);
  }

  Future<void> addWarehouse(Map<String, dynamic> newWarehousePayload,
      ValueNotifier<bool> isLoading) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('access_token');

      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(newWarehousePayload),
      );

      if (response.statusCode == 200) {
        await refetchWarehouses();
        notifyListeners();

        final responseData = jsonDecode(response.body);
        return responseData['message'];
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to add warehouse');
      }
    } catch (e) {
      throw Exception('Error adding warehouse: $e');
    }
  }

  Future<void> updateWarehouse(
      int? id,
      Map<String, dynamic> updatedWarehousePayload,
      ValueNotifier<bool> isLoading) async {
    if (id == null) throw Exception('Attempt error');

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('access_token');

      final response = await http.patch(
        Uri.parse('$baseUrl/$id'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(updatedWarehousePayload),
      );

      if (response.statusCode == 200) {
        await refetchWarehouses();
        notifyListeners();

        final responseData = jsonDecode(response.body);
        return responseData['message'];
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to update warehouse');
      }
    } catch (e) {
      throw Exception("Error updating warehouse: $e");
    }
  }

  Future<void> deleteWarehouse(int? id, ValueNotifier<bool> isLoading) async {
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
        await refetchWarehouses();
        notifyListeners();

        final responseData = jsonDecode(response.body);
        return responseData['message'];
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to delete warehouse');
      }
    } catch (e) {
      throw Exception("Error deleting warehouse: $e");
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
        throw Exception('Failed to load warehouse');
      }
    } catch (e) {
      throw Exception("Error fetching warehouse option: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchOptionPusat(
      {bool isInitialLoad = false, String searchQuery = ''}) async {
    if (_isLoading || (!_hasMoreData && !isInitialLoad)) return;

    if (isInitialLoad) {
      _listOptionPusat.clear();
    }

    _isLoading = true;
    notifyListeners();

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('access_token');

      final response =
          await http.get(Uri.parse('$baseUrl/option?kategori=Pusat'), headers: {
        'Authorization': 'Bearer $token',
      });

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        _listOptionPusat.addAll(responseData['data']);
      } else {
        throw Exception('Failed to load warehouse');
      }
    } catch (e) {
      throw Exception("Error fetching warehouse option: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> getDataOption() async {
    final url = Uri.parse('$baseUrl/option');
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    String token = prefs.getString('access_token').toString();

    try {
      _dataListOption.clear();
      notifyListeners();

      final response = await http.get(url, headers: {
        'Authorization': 'Bearer $token',
      });

      final Map<String, dynamic> responseData = jsonDecode(response.body);
      switch (response.statusCode) {
        case 200:
          if (responseData['data'] != null) {
            _dataListOption = responseData['data'];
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

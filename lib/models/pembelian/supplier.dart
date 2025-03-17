import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class Supplier {
  final int? id;
  final int? categoryId;
  final String? category;
  final String? name;
  final String? address;
  final String? city;
  final String? province;
  final String? state;
  final int? postCode;
  final String? contactName;
  final int? phone;
  final String? email;

  Supplier(
      {this.id,
      this.categoryId,
      this.category,
      this.name,
      this.address,
      this.city,
      this.province,
      this.state,
      this.postCode,
      this.contactName,
      this.phone,
      this.email});

  factory Supplier.fromJson(Map<String, dynamic> json) {
    return Supplier(
        id: json['id'] as int?,
        categoryId: json['kategori_pemasok_id'] as int?,
        category: json['kategori_pemasok'] != null
            ? json['kategori_pemasok']['nama'] as String?
            : null,
        name: json['nama'] ?? '',
        address: json['alamat'],
        city: json['kota'],
        province: json['provinsi'],
        state: json['negara'],
        postCode: int.tryParse(json['kode_pos']?.toString() ?? ''),
        contactName: json['nama_kontak'] ?? '',
        phone: int.tryParse(json['telp']?.toString() ?? ''),
        email: json['email']);
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'kategori_pemasok_id': categoryId,
      'kategori_pemasok': category,
      'nama': name,
      'alamat': address,
      'kota': city,
      'provinsi': province,
      'negara': state,
      'kode_pos': postCode,
      'nama_kontak': contactName,
      'telp': phone,
      'email': email
    };
  }
}

class SupplierService extends ChangeNotifier {
  final String baseUrl = '${dotenv.env['API_URL']}/pemasok';

  bool _isLoading = false;
  bool _hasMoreData = true;
  int _currentPage = 1;
  final int _itemsPerPage = 20;
  final List<Supplier> _suppliers = [];
  final List<dynamic> _listOption = [];
  List<dynamic> _dataListOption = [];
  final List<dynamic> _dataView = [];

  bool get isLoading => _isLoading;
  bool get hasMoreData => _hasMoreData;
  List<Supplier> get suppliers => _suppliers;
  List<dynamic> get listOption => _listOption;
  List<dynamic> get dataListOption => _dataListOption;
  List<dynamic> get dataView => _dataView;

  Future<void> fetchSuppliers(
      {bool isInitialLoad = false,
      String searchQuery = '',
      int? categoryId}) async {
    if (_isLoading || (!_hasMoreData && !isInitialLoad)) return;

    if (isInitialLoad) {
      _currentPage = 1;
      _hasMoreData = true;
      _suppliers.clear();
    }

    _isLoading = true;
    notifyListeners();

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('access_token');

      String url = '$baseUrl?page=$_currentPage&search=$searchQuery&';
      if (categoryId != null) {
        url += 'kategori_pemasok_id=$categoryId';
      }
      final response = await http.get(Uri.parse(url), headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json'
      });

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);

        final List<dynamic> dataList = responseData['data']['data'];

        List<Supplier> newSuppliers =
            dataList.map((item) => Supplier.fromJson(item)).toList();

        if (newSuppliers.length < _itemsPerPage) {
          _hasMoreData = false;
        }
        _suppliers.addAll(newSuppliers);
        _currentPage++;
      } else {
        throw Exception('Failed to load item');
      }
    } catch (e) {
      throw Exception("Error fetching item: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refetchSuppliers() async {
    _hasMoreData = true;
    await fetchSuppliers(isInitialLoad: true);
  }

  Future<void> addSupplier(
      Supplier newSupplier, ValueNotifier<bool> isLoading) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('access_token');

      final response = await http.post(Uri.parse(baseUrl),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json'
          },
          body: jsonEncode(newSupplier.toJson()));

      if (response.statusCode == 200) {
        await refetchSuppliers();
        notifyListeners();

        final responseData = jsonDecode(response.body);
        return responseData['message'];
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to add item');
      }
    } catch (e) {
      throw Exception('Error adding item: $e');
    }
  }

  Future<void> updateSupplier(
      int? id, Supplier updatedItem, ValueNotifier<bool> isLoading) async {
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
        body: jsonEncode(updatedItem.toJson()),
      );

      if (response.statusCode == 200) {
        await refetchSuppliers();
        notifyListeners();

        final responseData = jsonDecode(response.body);
        return responseData['message'];
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to update item');
      }
    } catch (e) {
      throw Exception("Error updating item: $e");
    }
  }

  Future<void> deleteSupplier(int? id, ValueNotifier<bool> isLoading) async {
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
        await refetchSuppliers();
        notifyListeners();

        final responseData = jsonDecode(response.body);
        return responseData['message'];
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to delete item');
      }
    } catch (e) {
      throw Exception("Error deleting item: $e");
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
        throw Exception('Failed to load supplier');
      }
    } catch (e) {
      throw Exception("Error fetching supplier option: $e");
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

      final responseData = jsonDecode(response.body);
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

  Future<void> getDataView(id) async {
    final url = Uri.parse('$baseUrl/$id');
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    String token = prefs.getString('access_token').toString();

    try {
      _dataView.clear();
      notifyListeners();

      final response = await http.get(url, headers: {
        'Authorization': 'Bearer $token',
      });

      final responseData = json.decode(response.body);
      switch (response.statusCode) {
        case 200:
          if (responseData['data'] != null) {
            _dataView.add(responseData['data']);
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

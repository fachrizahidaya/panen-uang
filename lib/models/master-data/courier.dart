import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class Courier {
  final int? id;
  final String? name;

  Courier({
    this.id,
    this.name,
  });

  factory Courier.fromJson(Map<String, dynamic> json) {
    return Courier(id: json['id'] as int?, name: json['nama'] ?? '');
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'nama': name};
  }
}

class CourierService extends ChangeNotifier {
  final String baseUrl = '${dotenv.env['API_URL']}/kurir';

  bool _isLoading = false;
  bool _hasMoreData = true;
  int _currentPage = 1;
  final int _itemsPerPage = 20;
  final List<Courier> _couriers = [];
  List<dynamic> _dataListOption = [];

  bool get isLoading => _isLoading;
  bool get hasMoreData => _hasMoreData;
  List<Courier> get couriers => _couriers;
  List<dynamic> get dataListOption => _dataListOption;

  Future<void> fetchCouriers(
      {bool isInitialLoad = false, String searchQuery = ''}) async {
    if (_isLoading || (!_hasMoreData && !isInitialLoad)) return;

    if (isInitialLoad) {
      _currentPage = 1;
      _hasMoreData = true;
      _couriers.clear();
    }

    _isLoading = true;
    notifyListeners();

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('access_token');

      final url = Uri.parse('$baseUrl?page=$_currentPage&search=$searchQuery');
      final response = await http.get(url, headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json'
      });

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);

        final List<dynamic> dataList = responseData['data']['data'];

        List<Courier> newCouriers =
            dataList.map((item) => Courier.fromJson(item)).toList();

        if (newCouriers.length < _itemsPerPage) {
          _hasMoreData = false;
        }
        _couriers.addAll(newCouriers);
        _currentPage++;
      } else {
        throw Exception('Failed to load couriers');
      }
    } catch (e) {
      throw Exception("Error fetching courier: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refetchCouriers() async {
    _hasMoreData = true;
    await fetchCouriers(isInitialLoad: true);
  }

  Future<void> addCourier(
      Courier newCourier, ValueNotifier<bool> isLoading) async {
    try {
      isLoading.value = true;

      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('access_token');

      final response = await http.post(Uri.parse(baseUrl),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json'
          },
          body: jsonEncode(newCourier.toJson()));

      if (response.statusCode == 200) {
        await refetchCouriers();
        notifyListeners();

        final responseData = jsonDecode(response.body);
        return responseData['message'];
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to add courier');
      }
    } catch (e) {
      throw Exception('Error adding courier: $e');
    }
  }

  Future<void> updateCourier(
      int? id, Courier updatedCourier, ValueNotifier<bool> isLoading) async {
    if (id == null) {
      throw Exception('Attempt error');
    }

    try {
      isLoading.value = true;

      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('access_token');

      final response = await http.patch(
        Uri.parse('$baseUrl/$id'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(updatedCourier.toJson()),
      );
      if (response.statusCode == 200) {
        await refetchCouriers();
        notifyListeners();

        final responseData = jsonDecode(response.body);
        return responseData['message'];
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to update courier');
      }
    } catch (e) {
      throw Exception("Error updating courier: $e");
    }
  }

  Future<void> deleteCourier(int? id, ValueNotifier<bool> isLoading) async {
    if (id == null) {
      throw Exception('Attempt error');
    }
    try {
      isLoading.value = true;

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
        await refetchCouriers();
        notifyListeners();
        final responseData = jsonDecode(response.body);
        return responseData['message'];
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to delete courier');
      }
    } catch (e) {
      throw Exception("Error deleting unit: $e");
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
}

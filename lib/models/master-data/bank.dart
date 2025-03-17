import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class Bank {
  final int? id;
  final String? name;

  Bank({
    this.id,
    this.name,
  });

  factory Bank.fromJson(Map<String, dynamic> json) {
    return Bank(id: json['id'] as int?, name: json['nama'] ?? '');
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'nama': name};
  }
}

class BankService extends ChangeNotifier {
  final String baseUrl = '${dotenv.env['API_URL']}/bank';

  bool _isLoading = false;
  bool _hasMoreData = true;
  int _currentPage = 1;
  final int _itemsPerPage = 20;
  final List<Bank> _banks = [];
  final List<dynamic> _listOption = [];

  bool get isLoading => _isLoading;
  bool get hasMoreData => _hasMoreData;
  List<Bank> get banks => _banks;
  List<dynamic> get listOption => _listOption;

  Future<void> fetchBanks(
      {bool isInitialLoad = false, String searchQuery = ''}) async {
    if (_isLoading || (!_hasMoreData && !isInitialLoad)) return;

    if (isInitialLoad) {
      _currentPage = 1;
      _hasMoreData = true;
      _banks.clear();
    }

    _isLoading = true;
    notifyListeners();

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('access_token');

      final response = await http.get(Uri.parse('$baseUrl?page=$_currentPage'),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json'
          });

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        final List<dynamic> dataList = responseData['data']['data'];

        List<Bank> newBanks =
            dataList.map((item) => Bank.fromJson(item)).toList();

        if (newBanks.length < _itemsPerPage) {
          _hasMoreData = false;
        }
        _banks.addAll(newBanks);
        _currentPage++;
      } else {
        throw Exception('Failed to load banks');
      }
    } catch (e) {
      throw Exception("Error fetching bank: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refetchBanks() async {
    _hasMoreData = true;
    await fetchBanks(isInitialLoad: true);
  }

  Future<void> addBank(Bank newBank, ValueNotifier<bool> isLoading) async {
    try {
      isLoading.value = true;

      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('access_token');

      final response = await http.post(Uri.parse(baseUrl),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json'
          },
          body: jsonEncode(newBank.toJson()));
      if (response.statusCode == 200) {
        await refetchBanks();
        notifyListeners();

        final responseData = jsonDecode(response.body);
        return responseData['message'];
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to add bank');
      }
    } catch (e) {
      throw Exception('Error adding bank: $e');
    }
  }

  Future<void> updateBank(
      int? id, Bank updatedBank, ValueNotifier<bool> isLoading) async {
    if (id == null) {
      throw Exception('Attempt error');
    }

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('access_token');

      final response = await http.patch(
        Uri.parse('$baseUrl/$id'), // Adjust endpoint as needed
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(updatedBank.toJson()),
      );

      if (response.statusCode == 200) {
        await refetchBanks();
        notifyListeners();

        final responseData = jsonDecode(response.body);
        return responseData['message'];
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to update bank');
      }
    } catch (e) {
      throw Exception("Error updating bank: $e");
    }
  }

  Future<void> deleteBank(int? id, ValueNotifier<bool> isLoading) async {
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
        await refetchBanks();
        notifyListeners();

        final responseData = jsonDecode(response.body);
        return responseData['message'];
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to delete bank');
      }
    } catch (e) {
      throw Exception("Error deleting bank: $e");
    }
  }

  Future<void> fetchOptions({
    bool isInitialLoad = false,
    String searchQuery = '',
  }) async {
    // Early exit if already loading or no more data left
    if (_isLoading || (!_hasMoreData && !isInitialLoad)) return;

    // Reset data if it's an initial load
    if (isInitialLoad) {
      _currentPage = 1;
      _hasMoreData = true;
      _banks.clear();
    }

    // Mark loading to prevent multiple requests
    _isLoading = true;
    notifyListeners();

    try {
      // Get the token from SharedPreferences
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('access_token');

      // Handle the case where the token is missing
      if (token == null) {
        throw Exception('Access token is missing');
      }

      // Make the HTTP request
      final response = await http.get(
        Uri.parse('$baseUrl?page=$_currentPage&search=$searchQuery'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      // Check for successful response
      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        final List<dynamic> dataList = responseData['data']['data'];

        // Convert the data into Area objects
        List<Bank> newBanks =
            dataList.map((item) => Bank.fromJson(item)).toList();

        // If less than the expected number of items, no more data to load
        if (newBanks.length < _itemsPerPage) {
          _hasMoreData = false;
        }

        // Add the newly fetched areas to the existing list
        _banks.addAll(newBanks);

        // Increment the page number for future requests
        _currentPage++;
      } else {
        throw Exception('Failed to load areas');
      }
    } catch (e) {
      // Handle any exceptions during the fetch
      throw Exception("Error fetching areas: $e");
    } finally {
      // Mark loading as complete
      _isLoading = false;
      notifyListeners();
    }
  }
}

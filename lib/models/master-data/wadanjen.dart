import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class Wadanjen {
  final int? id;
  final String? name;
  final String? address;
  final int? phoneNumber;
  final int? bankId;
  final String? bank;
  final int? accountNumber;
  final String? accountName;

  Wadanjen(
      {this.id,
      this.name,
      this.address,
      this.phoneNumber,
      this.bankId,
      this.bank,
      this.accountNumber,
      this.accountName});

  factory Wadanjen.fromJson(Map<String, dynamic> json) {
    return Wadanjen(
      id: json['id'] as int?,
      name: json['nama'] ?? '',
      address: json['alamat'] as String?,
      phoneNumber: int.tryParse(json['no_whatsapp']?.toString() ?? ''),
      bankId: json['bank_id'] as int?,
      bank: json['bank'] != null ? json['bank']['nama'] as String? : null,
      accountName: json['nama_rekening'] as String?,
      accountNumber: int.tryParse(json['no_rekening']?.toString() ?? ''),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama': name,
      'alamat': address,
      'no_whatsapp': phoneNumber,
      'bank': bank,
      'nama_rekening': accountName,
      'no_rekening': accountNumber
    };
  }
}

class WadanjenService extends ChangeNotifier {
  final String baseUrl = '${dotenv.env['API_URL']}/wadanjen';

  bool _isLoading = false;
  bool _hasMoreData = true;
  int _currentPage = 1;
  final int _itemsPerPage = 20;
  final List<Wadanjen> _wadanjens = [];

  bool get isLoading => _isLoading;
  bool get hasMoreData => _hasMoreData;
  List<Wadanjen> get wadanjens => _wadanjens;

  Future<void> fetchWadanjens(
      {bool isInitialLoad = false, String searchQuery = ''}) async {
    if (_isLoading || (!_hasMoreData && !isInitialLoad)) return;

    if (isInitialLoad) {
      _currentPage = 1;
      _hasMoreData = true;
      _wadanjens.clear();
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

        List<Wadanjen> newWadanjens =
            dataList.map((item) => Wadanjen.fromJson(item)).toList();

        if (newWadanjens.length < _itemsPerPage) {
          _hasMoreData = false;
        }
        _wadanjens.addAll(newWadanjens);
        _currentPage++;
      } else {
        throw Exception('Failed to load wadanjen');
      }
    } catch (e) {
      throw Exception("Error fetching wadanjen: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refetchWadanjens() async {
    _hasMoreData = true;
    await fetchWadanjens(isInitialLoad: true);
  }

  Future<void> addWadanjen(
      Wadanjen newWadanjen, ValueNotifier<bool> isLoading) async {
    try {
      isLoading.value = true;

      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('access_token');

      final response = await http.post(Uri.parse(baseUrl),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json'
          },
          body: jsonEncode(newWadanjen.toJson()));

      if (response.statusCode == 200) {
        await refetchWadanjens();
        notifyListeners();
        final responseData = jsonDecode(response.body);
        return responseData['message'];
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to add wadanjen');
      }
    } catch (e) {
      throw Exception('Error adding wadanjen: $e');
    }
  }

  Future<void> updateWadanjen(
      int? id, Wadanjen updatedWadanjen, ValueNotifier<bool> isLoading) async {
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
        body: jsonEncode(updatedWadanjen.toJson()),
      );
      if (response.statusCode == 200) {
        await refetchWadanjens();
        notifyListeners();
        final responseData = jsonDecode(response.body);
        return responseData['message'];
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to update wadanjen');
      }
    } catch (e) {
      throw Exception("Error updating wadanjen: $e");
    }
  }

  Future<void> deleteWadanjen(int? id, ValueNotifier<bool> isLoading) async {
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
        await refetchWadanjens();
        notifyListeners();
        final responseData = jsonDecode(response.body);
        return responseData['message'];
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to delete wadanjen');
      }
    } catch (e) {
      throw Exception("Error deleting wadanjen: $e");
    }
  }
}

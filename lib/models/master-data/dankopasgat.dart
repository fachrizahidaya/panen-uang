import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class Dankopasgat {
  final int? id;
  final String? name;
  final String? address;
  final int? areaId;
  final String? area;
  final int? phoneNumber;
  final int? bankId;
  final String? bank;
  final int? accountNumber;
  final String? accountName;

  Dankopasgat(
      {this.id,
      this.name,
      this.address,
      this.areaId,
      this.area,
      this.phoneNumber,
      this.bankId,
      this.bank,
      this.accountNumber,
      this.accountName});

  factory Dankopasgat.fromJson(Map<String, dynamic> json) {
    return Dankopasgat(
      id: json['id'] as int?,
      name: json['nama'] ?? '',
      address: json['alamat'] as String?,
      areaId: json['wilayah_id'] as int?,
      area: json['wilayah']['nama'] as String?,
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
      'wilayah_id': areaId,
      'alamat': address,
      'wilayah': area,
      'no_whatsapp': phoneNumber,
      'bank_id': bankId,
      'bank': bank,
      'nama_rekening': accountName,
      'no_rekening': accountNumber
    };
  }
}

class DankopasgatService extends ChangeNotifier {
  final String baseUrl = '${dotenv.env['API_URL']}/dankopasgat';

  bool _isLoading = false;
  bool _hasMoreData = true;
  int _currentPage = 1;
  final int _itemsPerPage = 20;
  final List<Dankopasgat> _dankopasgats = [];

  bool get isLoading => _isLoading;
  bool get hasMoreData => _hasMoreData;
  List<Dankopasgat> get dankopasgats => _dankopasgats;

  Future<void> fetchDankopasgats(
      {bool isInitialLoad = false,
      String searchQuery = '',
      int? areaId}) async {
    if (_isLoading || (!_hasMoreData && !isInitialLoad)) return;

    if (isInitialLoad) {
      _currentPage = 1;
      _hasMoreData = true;
      _dankopasgats.clear();
    }

    _isLoading = true;
    notifyListeners();

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('access_token');

      String url = '$baseUrl?page=$_currentPage&search=$searchQuery&';
      if (areaId != null) {
        url += 'wilayah_id=$areaId';
      }
      final response = await http.get(Uri.parse(url), headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json'
      });

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        final List<dynamic> dataList = responseData['data']['data'];

        List<Dankopasgat> newDankopasgats =
            dataList.map((item) => Dankopasgat.fromJson(item)).toList();

        if (newDankopasgats.length < _itemsPerPage) {
          _hasMoreData = false;
        }

        _dankopasgats.addAll(newDankopasgats);
        _currentPage++;
      } else {
        throw Exception('Failed to load dankopasgat');
      }
    } catch (e) {
      throw Exception("Error fetching dankopasgat: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refetchDankopasgats() async {
    _hasMoreData = true;
    await fetchDankopasgats(isInitialLoad: true);
  }

  Future<void> addDankopasgat(
      Dankopasgat newDankopasgat, ValueNotifier<bool> isLoading) async {
    try {
      isLoading.value = true;

      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('access_token');

      final response = await http.post(Uri.parse(baseUrl),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json'
          },
          body: jsonEncode(newDankopasgat.toJson()));

      if (response.statusCode == 200) {
        await refetchDankopasgats();
        notifyListeners();
        final responseData = jsonDecode(response.body);
        return responseData['message'];
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to add dankopasgat');
      }
    } catch (e) {
      throw Exception('Error adding dankopasgat: $e');
    }
  }

  Future<void> updateDankopasgat(int? id, Dankopasgat updatedDankopasgat,
      ValueNotifier<bool> isLoading) async {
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
        body: jsonEncode(updatedDankopasgat.toJson()),
      );

      if (response.statusCode == 200) {
        await refetchDankopasgats();
        notifyListeners();
        final responseData = jsonDecode(response.body);
        return responseData['message'];
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to update dankopasgat');
      }
    } catch (e) {
      throw Exception("Error updating dankopasgat: $e");
    }
  }

  Future<void> deleteDankopasgat(int? id, ValueNotifier<bool> isLoading) async {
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
        await refetchDankopasgats();
        notifyListeners();
        final responseData = jsonDecode(response.body);
        return responseData['message'];
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to delete dankopasgat');
      }
    } catch (e) {
      throw Exception("Error deleting dankopasgat: $e");
    }
  }
}

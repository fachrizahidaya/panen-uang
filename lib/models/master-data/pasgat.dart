import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class Pasgat {
  final int? id;
  final String? name;
  final String? kopasgat;
  final int? kopasgatId;
  final String? address;
  final String? outlet;
  final int? phoneNumber;
  final int? bankId;
  final String? bank;
  final int? accountNumber;
  final String? accountName;
  final DateTime? dateJoined;

  Pasgat({
    this.id,
    this.name,
    this.kopasgat,
    this.kopasgatId,
    this.address,
    this.outlet,
    this.phoneNumber,
    this.bankId,
    this.bank,
    this.accountNumber,
    this.accountName,
    this.dateJoined,
  });

  factory Pasgat.fromJson(Map<String, dynamic> json) {
    return Pasgat(
        id: json['id'] as int?,
        name: json['nama'] ?? '',
        kopasgatId: json['kopasgat_id'] as int?,
        kopasgat: json['kopasgat'] != null
            ? json['kopasgat']['nama'] as String?
            : null,
        address: json['alamat'] as String?,
        outlet: json['outlet'] as String?,
        phoneNumber: int.tryParse(json['no_whatsapp']?.toString() ?? ''),
        bankId: json['bank_id'] as int?,
        bank: json['bank'] != null ? json['bank']['nama'] as String? : null,
        accountName: json['nama_rekening'] as String?,
        accountNumber: int.tryParse(json['no_rekening']?.toString() ?? ''),
        dateJoined: json['tanggal_gabung'] != null
            ? DateTime.parse(json['tanggal_gabung'])
            : null);
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama': name,
      'kopasgat_id': kopasgatId,
      'kopasgat': kopasgat,
      'outlet': outlet,
      'alamat': address,
      'no_whatsapp': phoneNumber,
      'bank_id': bankId,
      'bank': bank,
      'nama_rekening': accountName,
      'no_rekening': accountNumber,
      'tanggal_gabung': dateJoined
    };
  }
}

class PasgatService extends ChangeNotifier {
  final String baseUrl = '${dotenv.env['API_URL']}/pasgat';

  bool _isLoading = false;
  bool _hasMoreData = true;
  int _currentPage = 1;
  final int _itemsPerPage = 20;
  final List<Pasgat> _pasgats = [];

  bool get isLoading => _isLoading;
  bool get hasMoreData => _hasMoreData;
  List<Pasgat> get pasgats => _pasgats;

  final List<dynamic> _dataView = [];
  List<dynamic> get dataView => _dataView;
  List<dynamic> _dataListOption = [];
  List<dynamic> get dataListOption => _dataListOption;
  List<dynamic> _dataGudangOption = [];
  List<dynamic> get dataGudangOption => _dataGudangOption;

  Future<void> fetchPasgats(
      {bool isInitialLoad = false,
      String searchQuery = '',
      int? kopasgatId}) async {
    if (_isLoading || (!_hasMoreData && !isInitialLoad)) return;

    if (isInitialLoad) {
      _currentPage = 1;
      _hasMoreData = true;
      _pasgats.clear();
    }

    _isLoading = true;
    notifyListeners();

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('access_token');

      String url = '$baseUrl?page=$_currentPage&search=$searchQuery';
      if (kopasgatId != null) {
        url += '&kopasgat_id=$kopasgatId';
      }
      final response = await http.get(Uri.parse(url), headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json'
      });

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        final List<dynamic> dataList = responseData['data']['data'];

        List<Pasgat> newPasgats =
            dataList.map((item) => Pasgat.fromJson(item)).toList();

        if (newPasgats.length < _itemsPerPage) {
          _hasMoreData = false;
        }
        _pasgats.addAll(newPasgats);
        _currentPage++;
      } else {
        throw Exception('Failed to load pasgat');
      }
    } catch (e) {
      throw Exception("Error fetching pasgat: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refetchPasgats() async {
    _hasMoreData = true;
    await fetchPasgats(isInitialLoad: true);
  }

  Future<void> addPasgat(
      Pasgat newPasgat, ValueNotifier<bool> isLoading) async {
    try {
      isLoading.value = true;
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('access_token');

      final response = await http.post(Uri.parse(baseUrl),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json'
          },
          body: jsonEncode(newPasgat.toJson()));

      if (response.statusCode == 200) {
        await refetchPasgats();
        notifyListeners();

        final responseData = jsonDecode(response.body);
        return responseData['message'];
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to add pasgat');
      }
    } catch (e) {
      throw Exception('Error adding pasgat: $e');
    }
  }

  Future<void> updatePasgat(
      int? id, Pasgat updatedPasgat, ValueNotifier<bool> isLoading) async {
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
        body: jsonEncode(updatedPasgat.toJson()),
      );

      if (response.statusCode == 200) {
        await refetchPasgats();
        notifyListeners();

        final responseData = jsonDecode(response.body);
        return responseData['message'];
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to update pasgat');
      }
    } catch (e) {
      throw Exception("Error updating pasgat: $e");
    }
  }

  Future<void> deletePasgat(int? id, ValueNotifier<bool> isLoading) async {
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
        await refetchPasgats();
        notifyListeners();

        final responseData = jsonDecode(response.body);
        return responseData['message'];
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to delete pasgat');
      }
    } catch (e) {
      throw Exception("Error deleting pasgat: $e");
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

  Future<void> getDataOptionByKopasgat() async {
    final url = Uri.parse('$baseUrl/option/by-kopasgat');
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

  Future<void> getDataGudang(pasgatId) async {
    final url = Uri.parse('$baseUrl/$pasgatId/gudang');
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    String token = prefs.getString('access_token').toString();

    try {
      _dataGudangOption.clear();
      notifyListeners();

      final response = await http.get(url, headers: {
        'Authorization': 'Bearer $token',
      });

      final responseData = jsonDecode(response.body);
      switch (response.statusCode) {
        case 200:
          if (responseData['data'] != null) {
            _dataGudangOption = responseData['data'];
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

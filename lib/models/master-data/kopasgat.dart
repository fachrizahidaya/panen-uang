import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class Kopasgat {
  final int? id;
  final String? name;
  final int? dankopasgatId;
  final String? dankopasgat;
  final String? address;
  final int? phoneNumber;
  final int? bankId;
  final String? bank;
  final int? accountNumber;
  final String? accountName;

  Kopasgat(
      {this.id,
      this.name,
      this.dankopasgatId,
      this.dankopasgat,
      this.address,
      this.phoneNumber,
      this.bankId,
      this.bank,
      this.accountNumber,
      this.accountName});

  factory Kopasgat.fromJson(Map<String, dynamic> json) {
    return Kopasgat(
      id: json['id'] as int?,
      name: json['nama'] ?? '',
      dankopasgatId: json['dankopasgat_id'] as int?,
      dankopasgat: json['dankopasgat']['nama'] ?? '',
      address: json['alamat'] as String?,
      phoneNumber: int.tryParse(json['no_whatsapp']?.toString() ?? ''),
      bankId: json['bank_id'] as int?,
      bank: json['bank']['nama'] as String?,
      accountName: json['nama_rekening'] as String?,
      accountNumber: int.tryParse(json['no_rekening']?.toString() ?? ''),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama': name,
      'dankopasgat_id': dankopasgatId,
      'dankopasgat': dankopasgat,
      'alamat': address,
      'no_whatsapp': phoneNumber,
      'bank_id': bankId,
      'bank': bank,
      'nama_rekening': accountName,
      'no_rekening': accountNumber
    };
  }
}

class KopasgatService extends ChangeNotifier {
  final String baseUrl = '${dotenv.env['API_URL']}/kopasgat';

  bool _isLoading = false;
  bool _hasMoreData = true;
  int _currentPage = 1;
  final int _itemsPerPage = 20;
  final List<Kopasgat> _kopasgats = [];
  List<dynamic> _dataListOption = [];
  List<dynamic> _dataGudangOption = [];
  final List<dynamic> _dataView = [];
  final List<dynamic> _listOption = [];
  List<dynamic> _dataGudangOptionKopasgat = [];

  bool get isLoading => _isLoading;
  bool get hasMoreData => _hasMoreData;
  List<Kopasgat> get kopasgats => _kopasgats;
  List<dynamic> get dataListOption => _dataListOption;
  List<dynamic> get dataView => _dataView;
  List<dynamic> get dataGudangOption => _dataGudangOption;
  List<dynamic> get dataGudangOptionKopasgat => _dataGudangOptionKopasgat;
  List<dynamic> get listOption => _listOption;

  Future<void> fetchKopasgats(
      {bool isInitialLoad = false,
      String searchQuery = '',
      int? dankopasgatId}) async {
    if (_isLoading || (!_hasMoreData && !isInitialLoad)) return;

    if (isInitialLoad) {
      _currentPage = 1;
      _hasMoreData = true;
      _kopasgats.clear();
    }

    _isLoading = true;
    notifyListeners();

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('access_token');

      String url = '$baseUrl?page=$_currentPage&search=$searchQuery';
      if (dankopasgatId != null) {
        url += '&dankopasgat_id=$dankopasgatId';
      }
      final response = await http.get(Uri.parse(url), headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json'
      });

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        final List<dynamic> dataList = responseData['data']['data'];

        List<Kopasgat> newKopasgats =
            dataList.map((item) => Kopasgat.fromJson(item)).toList();

        if (newKopasgats.length < _itemsPerPage) {
          _hasMoreData = false;
        }

        _kopasgats.addAll(newKopasgats);
        _currentPage++;
      } else {
        throw Exception('Failed to load kopasgat');
      }
    } catch (e) {
      throw Exception("Error fetching kopasgat: $e");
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
        throw Exception('Failed to load item');
      }
    } catch (e) {
      throw Exception("Error fetching barang option: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refetchKopasgats() async {
    _hasMoreData = true;
    await fetchKopasgats(isInitialLoad: true);
  }

  Future<void> addKopasgat(
      Kopasgat newKopasgat, ValueNotifier<bool> isLoading) async {
    try {
      isLoading.value = true;

      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('access_token');

      final response = await http.post(Uri.parse(baseUrl),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json'
          },
          body: jsonEncode(newKopasgat.toJson()));

      if (response.statusCode == 200) {
        await refetchKopasgats();
        notifyListeners();
        final responseData = jsonDecode(response.body);
        return responseData['message'];
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to add kopasgat');
      }
    } catch (e) {
      throw Exception('Error adding kopasgat: $e');
    }
  }

  Future<void> updateKopasgat(
      int? id, Kopasgat updatedKopasgat, ValueNotifier<bool> isLoading) async {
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
        body: jsonEncode(updatedKopasgat.toJson()),
      );

      if (response.statusCode == 200) {
        await refetchKopasgats();
        notifyListeners();
        final responseData = jsonDecode(response.body);
        return responseData['message'];
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to update kopasgat');
      }
    } catch (e) {
      throw Exception("Error updating kopasgat: $e");
    }
  }

  Future<void> deleteKopasgat(int? id, ValueNotifier<bool> isLoading) async {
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
        await refetchKopasgats();
        notifyListeners();
        final responseData = jsonDecode(response.body);
        return responseData['message'];
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to delete kopasgat');
      }
    } catch (e) {
      throw Exception("Error deleting kopasgat: $e");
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

  Future<void> getDataOptionByPasgat() async {
    final url = Uri.parse('$baseUrl/option/by-pasgat');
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

  Future<void> getDataGudangKopasgat(kopasgatId) async {
    final url = Uri.parse('$baseUrl/$kopasgatId/gudang');
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    String token = prefs.getString('access_token').toString();

    try {
      _dataGudangOptionKopasgat.clear();
      notifyListeners();

      final response = await http.get(url, headers: {
        'Authorization': 'Bearer $token',
      });

      final responseData = jsonDecode(response.body);
      switch (response.statusCode) {
        case 200:
          if (responseData['data'] != null) {
            _dataGudangOptionKopasgat = responseData['data'];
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

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class ReturnItemKopasgat {
  final int? id;
  final String? number;
  final DateTime? date;
  final int? kopasgatId;
  final String? kopasgat;
  final String? address;
  final String? status;
  final String? note;

  ReturnItemKopasgat(
      {this.id,
      this.number,
      this.date,
      this.kopasgatId,
      this.kopasgat,
      this.address,
      this.status,
      this.note});

  factory ReturnItemKopasgat.fromJson(Map<String, dynamic> json) {
    return ReturnItemKopasgat(
        id: json['id'] as int?,
        number: json['nomor'] ?? '',
        date: json['tanggal'] != null ? DateTime.parse(json['tanggal']) : null,
        kopasgatId: json['kopasgat_id'] as int?,
        kopasgat: json['kopasgat']['nama'] != null
            ? json['kopasgat']['nama'] as String?
            : null,
        address: json['alamat_pengiriman'] ?? '',
        status: json['status'] ?? '',
        note: json['notes'] ?? '');
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nomor': number,
      'tanggal': date,
      'kopasgat_id': kopasgatId,
      'kopasgat': kopasgat,
      'alamat_pengiriman': address,
      'status': status,
      'notes': note
    };
  }
}

class ReturnItemKopasgatService extends ChangeNotifier {
  final String baseUrl = '${dotenv.env['API_URL']}/retur-barang-kopasgat';

  bool _isLoading = false;
  bool _hasMoreData = true;
  int _currentPage = 1;
  final int _itemsPerPage = 20;
  final List<ReturnItemKopasgat> _returnItem = [];
  final List<dynamic> _dataView = [];

  bool get isLoading => _isLoading;
  bool get hasMoreData => _hasMoreData;
  List<ReturnItemKopasgat> get returnItem => _returnItem;
  List get dataView => _dataView;

  Future<void> fetchReturnItem({
    bool isInitialLoad = false,
    String searchQuery = '',
    int? kopasgatId,
    String? status,
    DateTime? beginDate,
    DateTime? endDate,
  }) async {
    if (_isLoading || (!_hasMoreData && !isInitialLoad)) return;

    if (isInitialLoad) {
      _currentPage = 1;
      _hasMoreData = true;
      _returnItem.clear();
    }

    _isLoading = true;
    notifyListeners();

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('access_token');

      String url = '$baseUrl?page=$_currentPage';
      final queryParams = {
        'search': searchQuery,
        'dari_tanggal': beginDate,
        'sampai_tanggal': endDate,
        'kopasgat_id': kopasgatId,
        'status': status,
      };
      queryParams.forEach((key, value) {
        if (value != null) {
          url += '&$key=$value';
        }
      });
      final response = await http.get(Uri.parse(url), headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json'
      });

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);

        final List<dynamic> dataList = responseData['data']['data'];

        List<ReturnItemKopasgat> newReturnItem =
            dataList.map((item) => ReturnItemKopasgat.fromJson(item)).toList();

        if (newReturnItem.length < _itemsPerPage) {
          _returnItem.addAll(newReturnItem);
          _currentPage++;
        }
      } else {
        throw Exception('Failed to load return');
      }
    } catch (e) {
      throw Exception("Error fetching return: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refetchReturnItem() async {
    _hasMoreData = true;
    await fetchReturnItem(isInitialLoad: true);
  }

  Future<void> addReturnItem(
      ReturnItemKopasgat newReturnItem, ValueNotifier<bool> isLoading) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('access_token');

      final response = await http.post(Uri.parse(baseUrl),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json'
          },
          body: jsonEncode(newReturnItem.toJson()));

      if (response.statusCode == 200) {
        await refetchReturnItem();
        notifyListeners();

        final responseData = jsonDecode(response.body);
        return responseData['message'];
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to add return');
      }
    } catch (e) {
      throw Exception('Error adding return: $e');
    }
  }

  Future<void> updateReturnItem(int? id, ReturnItemKopasgat updatedReturnItem,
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
        body: jsonEncode(updatedReturnItem.toJson()),
      );

      if (response.statusCode == 200) {
        await refetchReturnItem();
        notifyListeners();

        final responseData = jsonDecode(response.body);
        return responseData['message'];
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to update return');
      }
    } catch (e) {
      throw Exception("Error updating return: $e");
    }
  }

  Future<void> deleteReturnItem(int? id, ValueNotifier<bool> isLoading) async {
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
        await refetchReturnItem();
        notifyListeners();

        final responseData = jsonDecode(response.body);
        return responseData['message'];
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to delete return');
      }
    } catch (e) {
      throw Exception("Error deleting return: $e");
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

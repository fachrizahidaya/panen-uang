import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class SupplyAdjustment {
  final int? id;
  final String? number;
  final String? note;
  final int? picValue;
  final String? pic;
  final DateTime? date;
  final int? itemId;
  final String? item;
  final String? type;
  final int? qty;
  final int? unitId;
  final String? unit;

  SupplyAdjustment({
    this.id,
    this.number,
    this.note,
    this.picValue,
    this.pic,
    this.date,
    this.itemId,
    this.item,
    this.type,
    this.qty,
    this.unitId,
    this.unit,
  });

  factory SupplyAdjustment.fromJson(Map<String, dynamic> json) {
    return SupplyAdjustment(
        id: json['id'] as int?,
        number: json['nomor'] ?? '',
        note: json['catatan'] ?? '',
        picValue: json['user_id'] as int?,
        pic: json['penanggung_jawab'] != null
            ? json['penanggung_jawab']['name'] as String?
            : null,
        date: json['tanggal'] != null ? DateTime.parse(json['tanggal']) : null);
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nomor': number,
      'catatan': note,
      'penanggung_jawab': pic,
      'tanggal': date
    };
  }
}

class SupplyAdjustmentService extends ChangeNotifier {
  final String baseUrl = '${dotenv.env['API_URL']}/penyesuaian-persediaan';

  bool _isLoading = false;
  bool _hasMoreData = true;
  int _currentPage = 1;
  final int _itemsPerPage = 20;
  final List<SupplyAdjustment> _supplyAdjustment = [];
  final List<dynamic> _dataView = [];

  bool get isLoading => _isLoading;
  bool get hasMoreData => _hasMoreData;
  List<SupplyAdjustment> get supplyAdjustment => _supplyAdjustment;
  List get dataView => _dataView;

  Future<void> fetchSupplyAdjustment(
      {bool isInitialLoad = false,
      String searchQuery = '',
      int? userId,
      DateTime? beginDate,
      DateTime? endDate}) async {
    if (_isLoading || (!_hasMoreData && !isInitialLoad)) return;

    if (isInitialLoad) {
      _currentPage = 1;
      _hasMoreData = true;
      _supplyAdjustment.clear();
    }

    _isLoading = true;
    notifyListeners();

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('access_token');

      String url = '$baseUrl?page=$_currentPage';
      final queryParams = {
        'search': searchQuery,
        'mulai_tanggal': beginDate,
        'sampai_tanggal': endDate,
        'user_id': userId,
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

        List<SupplyAdjustment> newSupplyAdjustment =
            dataList.map((item) => SupplyAdjustment.fromJson(item)).toList();

        if (newSupplyAdjustment.length < _itemsPerPage) {
          _hasMoreData = false;
        }
        _supplyAdjustment.addAll(newSupplyAdjustment);
        _currentPage++;
      } else {
        throw Exception('Failed to load supply');
      }
    } catch (e) {
      throw Exception('Error fetching supply: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<SupplyAdjustment?> fetchSupplyAdjustmentDetail(int id) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('access_token');

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/$id'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        return SupplyAdjustment.fromJson(responseData['data']);
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(
            errorData['message'] ?? 'Failed to fetch adjustment detail');
      }
    } catch (e) {
      throw Exception('Error fetching adjustment detail: $e');
    }
  }

  Future<void> refetchSupplyAdjustment() async {
    _hasMoreData = true;
    await fetchSupplyAdjustment(isInitialLoad: true);
  }

  Future<void> addSupplyAdjustment(SupplyAdjustment newSupplyAdjustment,
      ValueNotifier<bool> isLoading) async {
    try {
      isLoading.value = true;
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('access_token');

      final response = await http.post(Uri.parse(baseUrl),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json'
          },
          body: jsonEncode(newSupplyAdjustment.toJson()));

      if (response.statusCode == 200) {
        await refetchSupplyAdjustment();
        notifyListeners();

        final responseData = jsonDecode(response.body);
        return responseData['message'];
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to add adjustment');
      }
    } catch (e) {
      throw Exception('Error adding adjustment: $e');
    }
  }

  Future<void> deleteSupplyAdjustment(
      int? id, ValueNotifier<bool> isLoading) async {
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
        await refetchSupplyAdjustment();
        notifyListeners();

        final responseData = jsonDecode(response.body);
        return responseData['message'];
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to delete adjustment');
      }
    } catch (e) {
      throw Exception("Error deleting adjustment: $e");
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

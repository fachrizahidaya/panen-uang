import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class ItemTransfer {
  final int? id;
  final String? number;
  final String? note;
  final DateTime? date;
  final int? warehouseFromId;
  final int? warehouseToId;
  final String? warehouseFrom;
  final String? warehouseTo;
  final int? itemId;
  final String? item;
  final int? unitId;
  final String? unit;
  final int? qty;
  final int? stockQty;
  final String? status;

  ItemTransfer(
      {this.id,
      this.number,
      this.note,
      this.date,
      this.warehouseFromId,
      this.warehouseToId,
      this.warehouseFrom,
      this.warehouseTo,
      this.itemId,
      this.item,
      this.unitId,
      this.unit,
      this.qty,
      this.stockQty,
      this.status});

  factory ItemTransfer.fromJson(Map<String, dynamic> json) {
    return ItemTransfer(
      id: json['id'] as int?,
      number: json['nomor'] ?? '',
      note: json['notes'] ?? '',
      status: json['status'] ?? '',
      warehouseFromId: json['gudang_sumber_id'] as int?,
      warehouseToId: json['gudang_tujuan_id'] as int?,
      date: json['tanggal'] != null ? DateTime.parse(json['tanggal']) : null,
      warehouseFrom: json['gudang_sumber'] != null
          ? json['gudang_sumber']['nama'] as String?
          : null,
      warehouseTo: json['gudang_tujuan'] != null
          ? json['gudang_tujuan']['nama'] as String?
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nomor': number,
      'catatan': note,
      'tanggal': date,
      'gudang_sumber_id': warehouseFromId,
      'gudang_tujuan_id': warehouseToId,
      'gudang_sumber': warehouseFrom,
      'gudang_tujuan': warehouseTo,
      'status': status
    };
  }
}

class ItemTransferService extends ChangeNotifier {
  final String baseUrl = '${dotenv.env['API_URL']}/pemindahan-barang';

  bool _isLoading = false;
  bool _hasMoreData = true;
  int _currentPage = 1;
  final int _itemsPerPage = 20;
  final List<ItemTransfer> _itemTransfer = [];
  final List<dynamic> _dataView = [];

  bool get isLoading => _isLoading;
  bool get hasMoreData => _hasMoreData;
  List<ItemTransfer> get itemTransfer => _itemTransfer;
  List get dataView => _dataView;

  Future<void> fetchItemTransfer(
      {bool isInitialLoad = false,
      String searchQuery = '',
      int? warehouseFromId,
      int? warehouseToId,
      String? status,
      DateTime? beginDate,
      DateTime? endDate}) async {
    if (_isLoading || (!_hasMoreData && !isInitialLoad)) return;

    if (isInitialLoad) {
      _currentPage = 1;
      _hasMoreData = true;
      _itemTransfer.clear();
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
        'gudang_sumber_id': warehouseFromId,
        'gudang_tujuan_id': warehouseToId,
        'status': status,
      };

      queryParams.forEach((key, value) {
        if (value != null) {
          url += '&$key=$value';
        }
      });

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );
      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        final List<dynamic> dataList = responseData['data']['data'];

        List<ItemTransfer> newItemTransfer =
            dataList.map((item) => ItemTransfer.fromJson(item)).toList();

        if (newItemTransfer.length < _itemsPerPage) {
          _hasMoreData = false;
        }
        _itemTransfer.addAll(newItemTransfer);
        _currentPage++;
      } else {
        throw Exception('Failed to load barang');
      }
    } catch (e) {
      throw Exception('Error fetching barang: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refetchItemTransfer() async {
    _hasMoreData = true;
    await fetchItemTransfer(isInitialLoad: true);
  }

  Future<void> addItemTransfer(
      ItemTransfer newItemTransfer, ValueNotifier<bool> isLoading) async {
    try {
      isLoading.value = true;
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('access_token');

      final response = await http.post(Uri.parse(baseUrl),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json'
          },
          body: jsonEncode(newItemTransfer.toJson()));

      if (response.statusCode == 200) {
        await refetchItemTransfer();
        notifyListeners();

        final responseData = jsonDecode(response.body);
        return responseData['message'];
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to add transfer');
      }
    } catch (e) {
      throw Exception('Error adding transfer: $e');
    }
  }

  Future<void> deleteItemTranfer(int? id, ValueNotifier<bool> isLoading) async {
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
        await refetchItemTransfer();
        notifyListeners();

        final responseData = jsonDecode(response.body);
        return responseData['message'];
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to delete transfer');
      }
    } catch (e) {
      throw Exception("Error deleting transfer: $e");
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

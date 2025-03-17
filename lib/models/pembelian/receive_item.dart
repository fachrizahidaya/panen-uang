import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class ReceiveItem {
  final int? id;
  final String? number;
  final String? orderNumber;
  final int? supplierId;
  final String? supplier;
  final String? documentNoSupplier;
  final int? courierId;
  final DateTime? receiveDate;
  final String? address;
  final String? status;
  final String? note;
  final int? orderNoId;
  final String? orderNo;
  final int? itemId;
  final String? itemName;
  final int? receiveUnitId;
  final String? receiveUnit;
  final int? receiveOrderedQty;
  final int? receiveQty;
  final int? receiveWarehouseId;
  final String? receiveWarehouse;

  ReceiveItem({
    this.id,
    this.number,
    this.orderNumber,
    this.supplierId,
    this.supplier,
    this.documentNoSupplier,
    this.courierId,
    this.receiveDate,
    this.address,
    this.status,
    this.note,
    this.orderNoId,
    this.orderNo,
    this.itemId,
    this.itemName,
    this.receiveUnitId,
    this.receiveUnit,
    this.receiveOrderedQty,
    this.receiveQty,
    this.receiveWarehouseId,
    this.receiveWarehouse,
  });

  factory ReceiveItem.fromJson(Map<String, dynamic> json) {
    return ReceiveItem(
      id: json['id'] as int?,
      number: json['nomor'] ?? '',
      courierId: json['kurir_id'] as int?,
      receiveDate:
          json['tanggal'] != null ? DateTime.parse(json['tanggal']) : null,
      address: json['alamat_pengiriman'] ?? '',
      note: json['notes'],
      status: json['status'],
      documentNoSupplier: json['no_pemesanan'],
      supplierId: json['pemasok_id'] as int?,
      supplier: json['pemasok']['nama'] != null
          ? json['pemasok']['nama'] as String?
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nomor': number,
      'kurir_id': courierId,
      'tanggal': receiveDate,
      'alamat': address,
      'notes': note,
      'status': status,
      'no_pemesanan': documentNoSupplier
    };
  }
}

class ReceiveItemService extends ChangeNotifier {
  final String baseUrl = '${dotenv.env['API_URL']}/terima-pembelian';

  bool _isLoading = false;
  bool _hasMoreData = true;
  int _currentPage = 1;
  final int _itemsPerPage = 20;
  final List<ReceiveItem> _receiveIten = [];
  final List<dynamic> _dataView = [];

  bool get isLoading => _isLoading;
  bool get hasMoreData => _hasMoreData;
  List<ReceiveItem> get receiveItem => _receiveIten;
  List get dataView => _dataView;

  Future<void> fetchReceiveItem({
    bool isInitialLoad = false,
    String searchQuery = '',
    int? supplierId,
    String? status,
    DateTime? beginDate,
    DateTime? endDate,
  }) async {
    if (_isLoading || (!_hasMoreData && !isInitialLoad)) return;

    if (isInitialLoad) {
      _currentPage = 1;
      _hasMoreData = true;
      _receiveIten.clear();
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
        'pemasok_id': supplierId,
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

        List<ReceiveItem> newReceiveItem =
            dataList.map((item) => ReceiveItem.fromJson(item)).toList();

        if (newReceiveItem.length < _itemsPerPage) {
          _receiveIten.addAll(newReceiveItem);
          _currentPage++;
        }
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

  Future<void> refetchReceiveItem() async {
    _hasMoreData = true;
    await fetchReceiveItem(isInitialLoad: true);
  }

  Future<void> addReceiveItem(
      ReceiveItem newReceiveItem, ValueNotifier<bool> isLoading) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('access_token');

      final response = await http.post(Uri.parse(baseUrl),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json'
          },
          body: jsonEncode(newReceiveItem.toJson()));

      if (response.statusCode == 200) {
        await refetchReceiveItem();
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

  Future<void> updateReceiveItem(int? id, ReceiveItem updatedReceiveItem,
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
        body: jsonEncode(updatedReceiveItem.toJson()),
      );

      if (response.statusCode == 200) {
        await refetchReceiveItem();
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

  Future<void> deleteReceiveItem(int? id, ValueNotifier<bool> isLoading) async {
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
        await refetchReceiveItem();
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

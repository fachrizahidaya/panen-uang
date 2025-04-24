import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class PurchaseOrder {
  final int? id;
  final String? number;
  final int? supplierId;
  final String? supplier;
  final DateTime? orderDate;
  final DateTime? overdue;
  final String? address;
  final String? status;
  final String? note;
  final int? subtotal;
  final int? total;
  final int? tax;
  final int? itemId;
  final String? itemName;
  final int? itemQty;
  final int? itemPrice;
  final int? itemDiscount;
  final int? itemDiscountPrice;
  final int? itemSubTotal;
  final int? itemTotalPrice;
  final int? itemTax;
  final int? warehouseId;
  final String? warehouseName;
  final int? unitId;
  final String? unitName;

  PurchaseOrder(
      {this.id,
      this.number,
      this.supplierId,
      this.supplier,
      this.orderDate,
      this.overdue,
      this.address,
      this.status,
      this.note,
      this.subtotal,
      this.total,
      this.tax,
      this.itemId,
      this.itemName,
      this.itemQty,
      this.itemPrice,
      this.itemDiscount,
      this.itemDiscountPrice,
      this.itemSubTotal,
      this.itemTotalPrice,
      this.itemTax,
      this.warehouseId,
      this.warehouseName,
      this.unitId,
      this.unitName});

  factory PurchaseOrder.fromJson(Map<String, dynamic> json) {
    return PurchaseOrder(
      id: json['id'] as int?,
      number: json['nomor'] ?? '',
      supplierId: json['pemasok_id'] as int?,
      supplier: json['pemasok']['nama'] != null
          ? json['pemasok']['nama'] as String?
          : null,
      orderDate: json['tanggal_pengiriman'] != null
          ? DateTime.parse(json['tanggal_pengiriman'])
          : null,
      overdue: json['jatuh_tempo'] != null
          ? DateTime.parse(json['jatuh_tempo'])
          : null,
      address: json['alamat_pengiriman'] ?? '',
      status: json['status'] ?? '',
      note: json['notes'] ?? '',
      subtotal: json['subtotal'] is int
          ? json['subtotal'] as int?
          : int.tryParse(json['subtotal']?.toString() ?? ''),
      total: json['total'] is int
          ? json['total'] as int?
          : int.tryParse(json['total']?.toString() ?? ''),
      tax: json['pajak'] is int
          ? json['pajak'] as int?
          : int.tryParse(json['pajak']?.toString() ?? ''),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nomor': number,
      'pemasok_id': supplierId,
      'pemasok': supplier,
      'tanggal_pengiriman': orderDate,
      'jatuh_tempo': overdue,
      'alamat_pengiriman': address,
      'notes': note,
      'status': status,
      'subtotal': subtotal,
      'total': total,
      'pajak': tax,
    };
  }
}

class PurchaseOrderService extends ChangeNotifier {
  final String baseUrl = '${dotenv.env['API_URL']}/pesanan-pembelian';

  bool _isLoading = false;
  bool _hasMoreData = true;
  int _currentPage = 1;
  final int _itemsPerPage = 20;
  final List<PurchaseOrder> _purchaseOrder = [];
  final List<dynamic> _dataView = [];
  List<dynamic> _dataList = [];

  bool get isLoading => _isLoading;
  bool get hasMoreData => _hasMoreData;
  List<PurchaseOrder> get purchaseOrder => _purchaseOrder;
  List get dataView => _dataView;
  List<dynamic> get dataList => _dataList;

  Future<void> fetchPurchaseOrder(
      {bool isInitialLoad = false,
      String searchQuery = '',
      int? supplierId,
      String? status,
      DateTime? beginDate,
      DateTime? endDate,
      DateTime? beginDueDate,
      DateTime? endDueDate}) async {
    if (_isLoading || (!_hasMoreData && !isInitialLoad)) return;

    if (isInitialLoad) {
      _currentPage = 1;
      _hasMoreData = true;
      _purchaseOrder.clear();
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
        'dari_jatuh_tempo': beginDueDate,
        'sampai_jatuh_tempo': endDueDate,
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

        List<PurchaseOrder> newPurchaseOrder =
            dataList.map((item) => PurchaseOrder.fromJson(item)).toList();

        if (newPurchaseOrder.length < _itemsPerPage) {
          _purchaseOrder.addAll(newPurchaseOrder);
          _currentPage++;
        }
      } else {
        throw Exception('Failed to load order');
      }
    } catch (e) {
      throw Exception("Error fetching order: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refetchPurchaseOrder() async {
    _hasMoreData = true;
    await fetchPurchaseOrder(isInitialLoad: true);
  }

  Future<void> addPurchaseOrder(
      PurchaseOrder newPurchaseOrder, ValueNotifier<bool> isLoading) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('access_token');

      final response = await http.post(Uri.parse(baseUrl),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json'
          },
          body: jsonEncode(newPurchaseOrder.toJson()));

      if (response.statusCode == 200) {
        await refetchPurchaseOrder();
        notifyListeners();

        final responseData = jsonDecode(response.body);
        return responseData['message'];
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to add order');
      }
    } catch (e) {
      throw Exception('Error adding order: $e');
    }
  }

  Future<void> updatePurchaseOrder(int? id, PurchaseOrder updatedPurchaseOrder,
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
        body: jsonEncode(updatedPurchaseOrder.toJson()),
      );

      if (response.statusCode == 200) {
        await refetchPurchaseOrder();
        notifyListeners();

        final responseData = jsonDecode(response.body);
        return responseData['message'];
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to update order');
      }
    } catch (e) {
      throw Exception("Error updating order: $e");
    }
  }

  Future<void> deletePurchaseOrder(
      int? id, ValueNotifier<bool> isLoading) async {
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
        await refetchPurchaseOrder();
        notifyListeners();

        final responseData = jsonDecode(response.body);
        return responseData['message'];
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to delete order');
      }
    } catch (e) {
      throw Exception("Error deleting order: $e");
    }
  }

  Future<void> getDataList(Map<String, dynamic> params) async {
    final url = Uri.parse(baseUrl).replace(queryParameters: params);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    String token = prefs.getString('access_token').toString();

    try {
      _dataList.clear();
      notifyListeners();

      final response = await http.get(url, headers: {
        'Authorization': 'Bearer $token',
      });

      final responseData = jsonDecode(response.body);
      switch (response.statusCode) {
        case 200:
          if (responseData['data'] != null) {
            _dataList = responseData['data']['data'];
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
}

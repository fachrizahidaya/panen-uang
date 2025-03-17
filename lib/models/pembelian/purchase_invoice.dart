import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class PurchaseInvoice {
  final int? id;
  final String? number;
  final String? documentFromSupplier;
  final int? supplierId;
  final String? supplier;
  final DateTime? date;
  final DateTime? overdue;
  final String? address;
  final String? status;
  final String? note;
  final int? subtotal;
  final int? total;
  final int? tax;
  final int? receiveId;
  final String? receiveNo;
  final int? itemId;
  final String? itemName;
  final int? itemQty;
  final int? itemPrice;
  final int? itemDiscount;
  final int? itemDiscountPrice;
  final int? itemSubTotal;
  final int? itemTotalPrice;

  PurchaseInvoice({
    this.id,
    this.number,
    this.documentFromSupplier,
    this.supplierId,
    this.supplier,
    this.date,
    this.overdue,
    this.address,
    this.status,
    this.note,
    this.subtotal,
    this.total,
    this.tax,
    this.receiveId,
    this.receiveNo,
    this.itemId,
    this.itemName,
    this.itemQty,
    this.itemPrice,
    this.itemDiscount,
    this.itemDiscountPrice,
    this.itemSubTotal,
    this.itemTotalPrice,
  });

  factory PurchaseInvoice.fromJson(Map<String, dynamic> json) {
    return PurchaseInvoice(
        id: json['id'] as int?,
        number: json['nomor'] ?? '',
        supplierId: json['pemasok_id'] as int?,
        supplier: json['pemasok']['nama'] != null
            ? json['pemasok']['nama'] as String?
            : null,
        date: json['tanggal'] != null ? DateTime.parse(json['tanggal']) : null,
        overdue: json['jatuh_tempo'] != null
            ? DateTime.parse(json['jatuh_tempo'])
            : null,
        address: json['alamat_pemasok'] ?? '',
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
        documentFromSupplier: json['no_faktur_pemasok']);
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nomor': number,
      'tanggal': date,
      'pemasok_id': supplierId,
      'pemasok': supplier,
      'jatuh_tempo': overdue,
      'alamat_pemasok': address,
      'notes': note,
      'status': status,
      'subtotal': subtotal,
      'total': total,
      'pajak': tax,
    };
  }
}

class PurchaseInvoiceService extends ChangeNotifier {
  final String baseUrl = '${dotenv.env['API_URL']}/faktur-pembelian';

  bool _isLoading = false;
  bool _hasMoreData = true;
  int _currentPage = 1;
  final int _itemsPerPage = 20;
  final List<PurchaseInvoice> _purchaseInvoice = [];
  final List<dynamic> _dataView = [];

  bool get isLoading => _isLoading;
  bool get hasMoreData => _hasMoreData;
  List<PurchaseInvoice> get purchaseInvoice => _purchaseInvoice;
  List get dataView => _dataView;

  Future<void> fetchPurchaseInvoice(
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
      _purchaseInvoice.clear();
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

        List<PurchaseInvoice> newPurchaseInvoice =
            dataList.map((item) => PurchaseInvoice.fromJson(item)).toList();

        if (newPurchaseInvoice.length < _itemsPerPage) {
          _purchaseInvoice.addAll(newPurchaseInvoice);
          _currentPage++;
        }
      } else {
        throw Exception('Failed to load invoice');
      }
    } catch (e) {
      throw Exception("Error fetching invoice: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refetchPurchaseInvoice() async {
    _hasMoreData = true;
    await fetchPurchaseInvoice(isInitialLoad: true);
  }

  Future<void> addPurchaseInvoice(
      PurchaseInvoice newPurchaseInvoice, ValueNotifier<bool> isLoading) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('access_token');

      final response = await http.post(Uri.parse(baseUrl),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json'
          },
          body: jsonEncode(newPurchaseInvoice.toJson()));

      if (response.statusCode == 200) {
        await refetchPurchaseInvoice();
        notifyListeners();

        final responseData = jsonDecode(response.body);
        return responseData['message'];
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to add invoice');
      }
    } catch (e) {
      throw Exception('Error adding invoice: $e');
    }
  }

  Future<void> updatePurchaseInvoice(
      int? id,
      PurchaseInvoice updatedPurchaseInvoice,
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
        body: jsonEncode(updatedPurchaseInvoice.toJson()),
      );

      if (response.statusCode == 200) {
        await refetchPurchaseInvoice();
        notifyListeners();

        final responseData = jsonDecode(response.body);
        return responseData['message'];
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to update invoice');
      }
    } catch (e) {
      throw Exception("Error updating invoice: $e");
    }
  }

  Future<void> deletePurchaseInvoice(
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
        await refetchPurchaseInvoice();
        notifyListeners();

        final responseData = jsonDecode(response.body);
        return responseData['message'];
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to delete invoice');
      }
    } catch (e) {
      throw Exception("Error deleting invoice: $e");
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

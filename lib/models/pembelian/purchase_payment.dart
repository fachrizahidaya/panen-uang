import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';

class PurchasePayment {
  final int? id;
  final String? number;
  final int? supplierId;
  final String? supplier;
  final DateTime? date;
  final String? note;
  final int? paymentMethodId;
  final String? paymentMethod;
  final int? invoiceId;
  final String? invoiceNumber;
  final int? receivable;
  final int? payment;
  final int? discount;
  final int? discountPrice;
  final int? paymentTotal;

  PurchasePayment(
      {this.id,
      this.number,
      this.supplierId,
      this.supplier,
      this.date,
      this.note,
      this.paymentMethodId,
      this.paymentMethod,
      this.invoiceId,
      this.invoiceNumber,
      this.receivable,
      this.payment,
      this.discount,
      this.discountPrice,
      this.paymentTotal});

  factory PurchasePayment.fromJson(Map<String, dynamic> json) {
    return PurchasePayment(
      id: json['id'] as int?,
      number: json['nomor'] ?? '',
      supplierId: json['pemasok_id'] as int?,
      supplier: json['pemasok']['nama'] != null
          ? json['pemasok']['nama'] as String?
          : null,
      date: json['tanggal'] != null ? DateTime.parse(json['tanggal']) : null,
      note: json['notes'] ?? '',
      paymentMethodId: json['metode_bayar_id'] as int?,
      paymentMethod: json['metode_bayar'] != null
          ? json['metode_bayar']['nama'] as String?
          : null,
      paymentTotal: json['jumlah_pembayaran'] is int
          ? json['jumlah_pembayaran'] as int?
          : int.tryParse(json['jumlah_pembayaran']?.toString() ?? ''),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nomor': number,
      'tanggal': date,
      'pemasok_id': supplierId,
      'metode_bayar_id': paymentMethodId,
      'pemasok': supplier,
      'notes': note,
      'jumlah_pembayaran': paymentTotal,
      'metode_bayar': paymentMethod
    };
  }
}

class PurchasePaymentService extends ChangeNotifier {
  final String baseUrl = '${dotenv.env['API_URL']}/pembayaran-pembelian';

  bool _isLoading = false;
  bool _hasMoreData = true;
  int _currentPage = 1;
  final int _itemsPerPage = 20;
  final List<PurchasePayment> _purchasePayment = [];
  final List<dynamic> _dataView = [];

  bool get isLoading => _isLoading;
  bool get hasMoreData => _hasMoreData;
  List<PurchasePayment> get purchasePayment => _purchasePayment;
  List get dataView => _dataView;

  Future<void> fetchPurchasePayment({
    bool isInitialLoad = false,
    String searchQuery = '',
    int? supplierId,
    DateTime? beginDate,
    DateTime? endDate,
  }) async {
    if (_isLoading || (!_hasMoreData && !isInitialLoad)) return;

    if (isInitialLoad) {
      _currentPage = 1;
      _hasMoreData = true;
      _purchasePayment.clear();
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

        List<PurchasePayment> newPurchasePayment =
            dataList.map((item) => PurchasePayment.fromJson(item)).toList();

        if (newPurchasePayment.length < _itemsPerPage) {
          _purchasePayment.addAll(newPurchasePayment);
          _currentPage++;
        }
      } else {
        throw Exception('Failed to load payment');
      }
    } catch (e) {
      throw Exception("Error fetching payment: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refetchPurchasePayment() async {
    _hasMoreData = true;
    await fetchPurchasePayment(isInitialLoad: true);
  }

  Future<void> addPurchasePayment(
      PurchasePayment newPurchasePayment, ValueNotifier<bool> isLoading) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('access_token');

      final response = await http.post(Uri.parse(baseUrl),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json'
          },
          body: jsonEncode(newPurchasePayment.toJson()));

      if (response.statusCode == 200) {
        await refetchPurchasePayment();
        notifyListeners();

        final responseData = jsonDecode(response.body);
        return responseData['message'];
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to add payment');
      }
    } catch (e) {
      throw Exception('Error adding payment: $e');
    }
  }

  Future<void> updatePurchasePayment(
      int? id,
      PurchasePayment updatedPurchasePayment,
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
        body: jsonEncode(updatedPurchasePayment.toJson()),
      );

      if (response.statusCode == 200) {
        await refetchPurchasePayment();
        notifyListeners();

        final responseData = jsonDecode(response.body);
        return responseData['message'];
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to update payment');
      }
    } catch (e) {
      throw Exception("Error updating payment: $e");
    }
  }

  Future<void> deletePurchasePayment(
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
        await refetchPurchasePayment();
        notifyListeners();

        final responseData = jsonDecode(response.body);
        return responseData['message'];
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to delete payment');
      }
    } catch (e) {
      throw Exception("Error deleting payment: $e");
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

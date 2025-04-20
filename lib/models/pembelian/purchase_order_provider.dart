import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:printing/printing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class PurchaseOrderProvider {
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

  PurchaseOrderProvider(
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

  factory PurchaseOrderProvider.fromJson(Map<String, dynamic> json) {
    return PurchaseOrderProvider(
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

class PurchaseOrderProviderService extends ChangeNotifier {
  final String baseUrl = '${dotenv.env['API_URL']}/pesanan-pembelian';

  final bool _isLoading = false;
  bool _hasMoreData = true;
  final List<PurchaseOrderProvider> _purchase = [];
  List<dynamic> _dataList = [];
  List<dynamic> _dataListOpen = [];
  List<dynamic> _dataListPending = [];
  final List<dynamic> _dataView = [];
  final List<dynamic> _tempListBarang = [];
  final List<dynamic> _dataListOption = [];

  bool get isLoading => _isLoading;
  bool get hasMoreData => _hasMoreData;
  List<PurchaseOrderProvider> get purchase => _purchase;
  List get dataView => _dataView;
  List get tempListBarang => _tempListBarang;
  List<dynamic> get dataList => _dataList;
  List<dynamic> get dataListOpen => _dataListOpen;
  List<dynamic> get dataListPending => _dataListPending;
  List get dataListOption => _dataListOption;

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

  Future<void> refetchPurchase() async {
    _hasMoreData = true;
  }

  Future<void> downloadAndPrintPurchaseOrderPdf(id) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('access_token').toString();

      final url =
          Uri.parse('https://mjs.tyntech.net/pesanan-pembelian/$id/print-pdf');
      final response = await http.get(
        url,
        //     headers: {
        //   'Authorization': 'Bearer $token',
        // }
      );

      if (response.statusCode == 200) {
        final dir = await getTemporaryDirectory();
        final filePath = '${dir.path}/pesanan_pembelian_$id.pdf';
        final file = File(filePath);
        await file.writeAsBytes(response.bodyBytes);

        // Print or preview the PDF
        await Printing.layoutPdf(onLayout: (_) => file.readAsBytesSync());
      } else {
        throw Exception("Failed to download PDF: ${response.reasonPhrase}");
      }
    } catch (e) {
      throw Exception("Error downloading Receive Item PDF: $e");
    }
  }

  Future<void> addPurchase(formData) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('access_token');

      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json'
        },
        body: jsonEncode(formData),
      );

      final responseData = jsonDecode(response.body);
      if (response.statusCode == 200) {
        return responseData['message'];
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? responseData['message']);
      }
    } catch (e) {
      throw Exception('Error simpan penjualan: $e');
    }
  }

  Future<void> updatePurchase(int? id, PurchaseOrderProvider updatedPurchase,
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
        body: jsonEncode(updatedPurchase.toJson()),
      );

      if (response.statusCode == 200) {
        await refetchPurchase();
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

  Future<void> deletePurchaseOrder(int? id) async {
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
        await refetchPurchase();
        notifyListeners();

        final responseData = jsonDecode(response.body);
        return responseData['message'];
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Data gagal dihapus');
      }
    } catch (e) {
      throw Exception("Data gagal dihapus: $e");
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

  Future<void> getDataOpen(Map<String, String?> params) async {
    final url = Uri.parse('$baseUrl/open').replace(queryParameters: params);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    String token = prefs.getString('access_token').toString();

    try {
      _dataListOpen.clear();
      notifyListeners();

      final response = await http.get(url, headers: {
        'Authorization': 'Bearer $token',
      });

      final responseData = jsonDecode(response.body);
      switch (response.statusCode) {
        case 200:
          if (responseData['data'] != null) {
            _dataListOpen = responseData['data'];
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

  Future<void> getDataPending(Map<String, String?> params) async {
    final url = Uri.parse('$baseUrl/pending').replace(queryParameters: params);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    String token = prefs.getString('access_token').toString();

    try {
      _dataListPending.clear();
      notifyListeners();

      final response = await http.get(url, headers: {
        'Authorization': 'Bearer $token',
      });

      final responseData = jsonDecode(response.body);
      switch (response.statusCode) {
        case 200:
          if (responseData['data'] != null) {
            _dataListPending = responseData['data'];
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

  Future<void> getDataListOption(
      String endPoint, Map<String, dynamic> params) async {
    final url = Uri.parse('$baseUrl$endPoint');
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    String token = prefs.getString('access_token').toString();

    try {
      _dataListOption.clear();
      notifyListeners();

      final response = await http.get(url, headers: {
        'Authorization': 'Bearer $token',
      });

      final responseData = json.decode(response.body);
      switch (response.statusCode) {
        case 200:
          if (responseData['data'] != null) {
            _dataListOption.add(responseData['data']);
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

  Future<void> setTempListBarang(dataBarang) async {
    _tempListBarang.add(dataBarang);
    notifyListeners();
  }
}

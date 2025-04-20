import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:printing/printing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class PurchaseInvoiceProvider {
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

  PurchaseInvoiceProvider({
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

  factory PurchaseInvoiceProvider.fromJson(Map<String, dynamic> json) {
    return PurchaseInvoiceProvider(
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

class PurchaseInvoiceProviderService extends ChangeNotifier {
  final String baseUrl = '${dotenv.env['API_URL']}/faktur-pembelian';

  final bool _isLoading = false;
  bool _hasMoreData = true;
  final List<PurchaseInvoiceProvider> _invoice = [];
  List<dynamic> _dataList = [];
  List<dynamic> _dataListOpen = [];
  List<dynamic> _dataListPending = [];
  final List<dynamic> _dataView = [];
  final List<dynamic> _tempListBarang = [];
  final List<dynamic> _dataListOption = [];
  List get dataListOption => _dataListOption;

  bool get isLoading => _isLoading;
  bool get hasMoreData => _hasMoreData;
  List<PurchaseInvoiceProvider> get invoice => _invoice;
  List get dataView => _dataView;
  List get tempListBarang => _tempListBarang;
  List<dynamic> get dataList => _dataList;
  List<dynamic> get dataListOpen => _dataListOpen;
  List<dynamic> get dataListPending => _dataListPending;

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

  Future<void> refetchPurchaseInvoice() async {
    _hasMoreData = true;
  }

  Future<void> downloadAndPrintPurchaseInvoicePdf(int id) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('access_token').toString();

      final url =
          Uri.parse('https://mjs.tyntech.net/faktur-pembelian/$id/print-pdf');
      final response = await http.get(
        url,
        // headers: {
        //   'Authorization': 'Bearer $token',
        // }
      );

      if (response.statusCode == 200) {
        final dir = await getTemporaryDirectory();
        final filePath = '${dir.path}/faktur_pembelian_$id.pdf';
        final file = File(filePath);
        await file.writeAsBytes(response.bodyBytes);

        // Print or preview the PDF
        await Printing.layoutPdf(onLayout: (_) => file.readAsBytesSync());
      } else {
        throw Exception('Failed to load PDF: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error printing PDF: $e');
    }
  }

  Future<void> addPurchaseInvoice(formData) async {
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
      throw Exception('Error simpan invoice: $e');
    }
  }

  Future<void> updatePurchaseInvoice(
      int? id,
      PurchaseInvoiceProvider updatedPurchaseInvoice,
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
        throw Exception(errorData['message'] ?? 'Failed to update item');
      }
    } catch (e) {
      throw Exception("Error updating item: $e");
    }
  }

  Future<void> deletePurchaseInvoice(int? id) async {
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
    final url = Uri.parse('$baseUrl$endPoint').replace(queryParameters: params);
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

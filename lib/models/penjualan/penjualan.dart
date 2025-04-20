import 'dart:convert';
import 'dart:ffi';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:printing/printing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class Penjualan {
  final int? id;
  final String? nomor;
  final DateTime? tanggal;
  final Float? subtotal;
  final Float? diskon;
  final int? total;
  final String? status;
  final String? notes;
  final int? pasgatId;
  final String? outlet;
  final String? namaPasgat;
  // final int? orderNoId;
  // final String? orderNo;
  // final int? itemId;
  // final String? itemName;
  // final int? receiveUnitId;
  // final String? receiveUnit;
  // final int? receiveOrderedQty;
  // final int? receiveQty;
  // final int? receiveWarehouseId;
  // final String? receiveWarehouse;

  Penjualan({
    this.id,
    this.nomor,
    this.tanggal,
    this.subtotal,
    this.diskon,
    this.total,
    this.status,
    this.notes,
    this.pasgatId,
    this.outlet,
    this.namaPasgat,
    // this.orderNoId,
    // this.orderNo,
    // this.itemId,
    // this.itemName,
    // this.receiveUnitId,
    // this.receiveUnit,
    // this.receiveOrderedQty,
    // this.receiveQty,
    // this.receiveWarehouseId,
    // this.receiveWarehouse,
  });

  factory Penjualan.fromJson(Map<String, dynamic> json) {
    return Penjualan(
      id: json['id'] as int?,
      nomor: json['nomor'] ?? '',
      tanggal: json['tanggal'] != null ? DateTime.parse(json['tanggal']) : null,
      notes: json['notes'],
      pasgatId: json['pasgat_id'] as int?,
      status: json['status'] as String,
      outlet: json['pasgat']['outlet'] as String,
      namaPasgat: json['pasgat']['nama'] as String,
      total: json['total'] as int,
      // itemId: json['terima_pembelian_barang']['id'] as int?,
      // itemName: json['terima_pembelian_barang']['barang']['nama'] ?? '',
      // receiveUnitId: json['terima_pembelian_barang']['satuan_id'] as int?,
      // receiveUnit: json['terima_pembelian_barang']['satuan']['nama'],
      // receiveOrderedQty: int.tryParse(
      //     json['terima_pembelian_barang']['qty_terima']?.toString() ?? ''),
      // receiveQty: int.tryParse(
      //     json['terima_pembelian_barang']['qty_pesanan']?.toString() ?? ''),
      // receiveWarehouseId:
      //     json['terima_pembelian_barang']['gudang_id'] as int?,
      // receiveWarehouse: json['terima_pembelian_barang']['gudang']['nama']
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nomor': nomor,
      'tanggal': tanggal,
      'subtotal': subtotal,
      'diskon': diskon,
      'status': status,
      'notes': notes,
      // 'terima_pembelian_barang': itemName,
    };
  }
}

class PenjualanService extends ChangeNotifier {
  final String baseUrl = '${dotenv.env['API_URL']}/penjualan';

  bool _isLoading = false;
  bool _hasMoreData = true;
  final List<Penjualan> _penjualan = [];
  List<dynamic> _dataList = [];
  List<dynamic> _dataListOpen = [];
  List<dynamic> _dataListPending = [];
  final List<dynamic> _dataView = [];
  final List<dynamic> _tempListBarang = [];

  bool get isLoading => _isLoading;
  bool get hasMoreData => _hasMoreData;
  List<Penjualan> get penjualan => _penjualan;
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

  Future<void> refetchPenjualan() async {
    _hasMoreData = true;
    // await fetchPenjualan(isInitialLoad: true);
  }

  Future<void> downloadAndPrintPenjualanPdf(id) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('access_token').toString();

      final url = Uri.parse('https://mjs.tyntech.net/penjualan/$id/print-pdf');
      final response = await http.get(
        url,
        //     headers: {
        //   'Authorization': 'Bearer $token',
        // }
      );

      if (response.statusCode == 200) {
        final dir = await getTemporaryDirectory();
        final filePath = '${dir.path}/penjualan_$id.pdf';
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

  Future<void> addPenjualan(formData) async {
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

  Future<void> updatePenjualan(int? id, Penjualan updatedPenjualan,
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
        body: jsonEncode(updatedPenjualan.toJson()),
      );

      if (response.statusCode == 200) {
        await refetchPenjualan();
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

  Future<void> deletePenjualan(int? id) async {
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
        // await refetchPenjualan();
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

  Future<void> setTempListBarang(dataBarang) async {
    _tempListBarang.add(dataBarang);
    notifyListeners();
  }
}

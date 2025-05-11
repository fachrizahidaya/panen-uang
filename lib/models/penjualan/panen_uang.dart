import 'dart:convert';
import 'dart:ffi';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class PanenUang {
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

  PanenUang({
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

  factory PanenUang.fromJson(Map<String, dynamic> json) {
    return PanenUang(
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

class PanenUangService extends ChangeNotifier {
  final String baseUrl = '${dotenv.env['API_URL']}/panen-uang';

  final bool _isLoading = false;
  final bool _hasMoreData = true;
  final List<PanenUang> _penjualan = [];
  List<dynamic> _dataList = [];
  final List<dynamic> _dataView = [];

  bool get isLoading => _isLoading;
  bool get hasMoreData => _hasMoreData;
  List<PanenUang> get penjualan => _penjualan;
  List get dataList => _dataList;
  List get dataView => _dataView;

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

  Future<void> buatPanenUang(String id) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('access_token');

      final response = await http.post(
        Uri.parse('$baseUrl/buat')
            .replace(queryParameters: {'tutup_buku_id': id}),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        notifyListeners();

        final responseData = jsonDecode(response.body);
        return responseData['message'];
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Hitung panen uang gagal');
      }
    } catch (e) {
      throw Exception("Error hitung panen uang: $e");
    }
  }

  Future<void> hitungPanenUang(String id) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('access_token');

      final response = await http.get(
        Uri.parse('$baseUrl/hitung?komisi_id=$id'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        notifyListeners();

        final responseData = jsonDecode(response.body);
        return responseData['message'];
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Hitung panen uang gagal');
      }
    } catch (e) {
      throw Exception("Error hitung panen uang: $e");
    }
  }

  Future<void> delete(int id) async {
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

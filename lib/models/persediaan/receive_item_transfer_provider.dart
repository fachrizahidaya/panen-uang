import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:panen_uang_app/models/persediaan/item_transfer_provider.dart';
import 'package:path_provider/path_provider.dart';
import 'package:printing/printing.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ReceiveItemTransferProvider {
  final int? id;
  final String? number;
  final String? note;
  final DateTime? date;
  final int? itemTransferId;
  final String? itemTransfer;
  final int? warehouseFromId;
  final int? warehouseToId;
  final String? warehouseFrom;
  final String? warehouseTo;
  final int? itemId;
  final String? item;
  final int? unitId;
  final String? unit;
  final int? qty;
  final int? receiveQty;

  ReceiveItemTransferProvider(
      {this.id,
      this.number,
      this.note,
      this.date,
      this.itemTransferId,
      this.itemTransfer,
      this.warehouseFromId,
      this.warehouseToId,
      this.warehouseFrom,
      this.warehouseTo,
      this.itemId,
      this.item,
      this.unitId,
      this.unit,
      this.qty,
      this.receiveQty});

  factory ReceiveItemTransferProvider.fromJson(Map<String, dynamic> json) {
    return ReceiveItemTransferProvider(
      id: json['id'] as int?,
      number: json['nomor'] ?? '',
      note: json['catatan'] ?? '',
      warehouseFromId: json['gudang_sumber_id'] as int?,
      warehouseToId: json['gudang_tujuan_id'] as int?,
      date: json['tanggal'] != null ? DateTime.parse(json['tanggal']) : null,
      itemTransferId: json['pemindahan_barang_id'] as int?,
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
      'pemindahan_barang_id': itemTransferId,
      'gudang_sumber_id': warehouseFromId,
      'gudang_tujuan_id': warehouseToId,
      'gudang_sumber': warehouseFrom,
      'gudang_tujuan': warehouseTo,
    };
  }
}

class ReceiveItemTransferProviderService extends ChangeNotifier {
  final String baseUrl = '${dotenv.env['API_URL']}/terima-pemindahan-barang';

  final bool _isLoading = false;
  bool _hasMoreData = true;
  final List<ReceiveItemTransferProvider> _receiveItemTransfer = [];
  List<dynamic> _dataList = [];
  List<dynamic> _dataListOpen = [];
  List<dynamic> _dataListPending = [];
  final List<dynamic> _dataView = [];
  final List<dynamic> _tempListBarang = [];
  final List<dynamic> _dataListOption = [];

  bool get isLoading => _isLoading;
  bool get hasMoreData => _hasMoreData;
  List<ReceiveItemTransferProvider> get receiveItemTransfer =>
      _receiveItemTransfer;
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

  Future<void> refetchReceiveItemTransfer() async {
    _hasMoreData = true;
  }

  Future<void> downloadAndPrintReceiveItemTransferPdf(id) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('access_token').toString();

      final url = Uri.parse(
          'https://mjs.tyntech.net/terima-pemindahan-barang/$id/print-pdf');
      final response = await http.get(
        url,
        //     headers: {
        //   'Authorization': 'Bearer $token',
        // }
      );

      if (response.statusCode == 200) {
        final dir = await getTemporaryDirectory();
        final filePath = '${dir.path}/terima-pemindahan-barang_$id.pdf';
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

  Future<void> addReceiveItemTransfer(formData) async {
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

  Future<void> updatePurchase(int? id, ItemTransferProvider updatedItemTransfer,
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
        body: jsonEncode(updatedItemTransfer.toJson()),
      );

      if (response.statusCode == 200) {
        await refetchReceiveItemTransfer();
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
        await refetchReceiveItemTransfer();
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

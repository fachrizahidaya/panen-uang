import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class ReceiveItemTransfer {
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

  ReceiveItemTransfer(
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

  factory ReceiveItemTransfer.fromJson(Map<String, dynamic> json) {
    return ReceiveItemTransfer(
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

class ReceiveItemTransferService extends ChangeNotifier {
  final String baseUrl = '${dotenv.env['API_URL']}/terima-pemindahan-barang';

  bool _isLoading = false;
  bool _hasMoreData = true;
  int _currentPage = 1;
  final int _itemsPerPage = 20;
  final List<ReceiveItemTransfer> _receiveItemTransfer = [];
  final List<dynamic> _dataView = [];

  bool get isLoading => _isLoading;
  bool get hasMoreData => _hasMoreData;
  List<ReceiveItemTransfer> get receiveItemTransfer => _receiveItemTransfer;
  List get dataView => _dataView;

  Future<void> fetchReceiveItemTransfer(
      {bool isInitialLoad = false,
      String searchQuery = '',
      int? warehouseFromId,
      int? warehouseToId,
      DateTime? beginDate,
      DateTime? endDate}) async {
    if (_isLoading || (!_hasMoreData && !isInitialLoad)) return;

    if (isInitialLoad) {
      _currentPage = 1;
      _hasMoreData = true;
      _receiveItemTransfer.clear();
    }

    _isLoading = true;
    notifyListeners();

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('access_token');
      String url = '$baseUrl?page=$_currentPage&search=$searchQuery';
      final queryParams = {
        'search': searchQuery,
        'mulai_tanggal': beginDate,
        'sampai_tanggal': endDate,
        'gudang_sumber_id': warehouseFromId,
        'gudang_tujuan_id': warehouseToId,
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

        List<ReceiveItemTransfer> newReceiveItemTransfer =
            dataList.map((item) => ReceiveItemTransfer.fromJson(item)).toList();

        if (newReceiveItemTransfer.length < _itemsPerPage) {
          _hasMoreData = false;
        }
        _receiveItemTransfer.addAll(newReceiveItemTransfer);
        _currentPage++;
      } else {
        throw Exception('Failed to load penerimaan');
      }
    } catch (e) {
      throw Exception('Error fetching penerimaan: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refetchReceiveItemTransfer() async {
    _hasMoreData = true;
    await fetchReceiveItemTransfer(isInitialLoad: true);
  }

  Future<void> addReceiveItemTransfer(ReceiveItemTransfer newItemTransfer,
      ValueNotifier<bool> isLoading) async {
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
        await refetchReceiveItemTransfer();
        notifyListeners();

        final responseData = jsonDecode(response.body);
        return responseData['message'];
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to add penerimaan');
      }
    } catch (e) {
      throw Exception('Error adding penerimaan: $e');
    }
  }

  Future<void> deleteReceiveItemTranfer(
      int? id, ValueNotifier<bool> isLoading) async {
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
        await refetchReceiveItemTransfer();
        notifyListeners();

        final responseData = jsonDecode(response.body);
        return responseData['message'];
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to delete penerimaan');
      }
    } catch (e) {
      throw Exception("Error deleting penerimaan: $e");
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

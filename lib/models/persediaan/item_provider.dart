import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class ItemProvider {
  final int? id;
  final String? name;
  final String? sku;
  final String? barcode;
  final int? categoryId;
  final String? category;
  final int? unitSellId;
  final String? unitSell;
  final int? unitPriceSell;
  final int? minStockSell;
  final int? unitSupplyId;
  final String? unitSupply;
  final int? sellPrice;
  final int? conversion;
  final String? picture;

  ItemProvider({
    this.id,
    this.name,
    this.sku,
    this.barcode,
    this.categoryId,
    this.category,
    this.unitSellId,
    this.unitSell,
    this.unitPriceSell,
    this.minStockSell,
    this.unitSupplyId,
    this.unitSupply,
    this.sellPrice,
    this.conversion,
    this.picture,
  });

  factory ItemProvider.fromJson(Map<String, dynamic> json) {
    return ItemProvider(
        id: json['id'] as int?,
        name: json['nama'] ?? '',
        sku: json['sku'],
        barcode: json['barcode'],
        categoryId: json['kategori_barang_id'] as int?,
        category: json['kategori_barang'] != null
            ? json['kategori_barang']['nama'] as String?
            : null,
        unitSellId: json['satuan_beli_id'] as int?,
        unitSell: json['satuan_beli'] != null
            ? json['satuan_beli']['nama'] as String?
            : null,
        unitPriceSell: int.tryParse(json['harga_beli']?.toString() ?? ''),
        minStockSell: int.tryParse(json['min_stok']?.toString() ?? ''),
        unitSupplyId: json['satuan_jual_id'] as int?,
        unitSupply: json['satuan_jual'] != null
            ? json['satuan_jual']['nama'] as String?
            : null,
        sellPrice: int.tryParse(json['harga_jual']?.toString() ?? ''),
        conversion: int.tryParse(json['konversi']?.toString() ?? ''),
        picture: json['gambar']);
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama': name,
      'sku': sku,
      'barcode': barcode,
      'kategori_barang_id': categoryId,
      'kategori_barang': category,
      'satuan_beli_id': unitSellId,
      'satuan_beli': unitSell,
      'harga_beli': unitPriceSell,
      'min_stok': minStockSell,
      'satuan_jual_id': unitSupplyId,
      'satuan_jual': unitSupply,
      'harga_jual': sellPrice,
      'konversi': conversion,
      'gambar': picture
    };
  }
}

class ItemProviderService extends ChangeNotifier {
  final String baseUrl = '${dotenv.env['API_URL']}/barang';

  final bool _isLoading = false;
  bool _hasMoreData = true;
  final List<ItemProvider> _item = [];
  List<dynamic> _dataList = [];
  List<dynamic> _dataListOpen = [];
  List<dynamic> _dataListPending = [];
  final List<dynamic> _dataView = [];
  final List<dynamic> _tempListBarang = [];

  bool get isLoading => _isLoading;
  bool get hasMoreData => _hasMoreData;
  List<ItemProvider> get item => _item;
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

  Future<void> refetchItem() async {
    _hasMoreData = true;
  }

  Future<void> addItem(formData) async {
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

  Future<void> updateItem(
      int? id, ItemProvider updatedItem, ValueNotifier<bool> isLoading) async {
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
        body: jsonEncode(updatedItem.toJson()),
      );

      if (response.statusCode == 200) {
        await refetchItem();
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

  Future<void> deleteItem(int? id) async {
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
        await refetchItem();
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

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class Item {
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
  // final int? unitSupplyId;
  // final String? unitSupply;
  // final int? sellPrice;
  // final int? conversion;
  final String? picture;

  Item({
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
    // this.unitSupplyId,
    // this.unitSupply,
    // this.sellPrice,
    // this.conversion,
    this.picture,
  });

  factory Item.fromJson(Map<String, dynamic> json) {
    return Item(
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
        // unitSupplyId: json['satuan_jual_id'] as int?,
        // unitSupply: json['satuan_jual'] != null
        //     ? json['satuan_jual']['nama'] as String?
        //     : null,
        // sellPrice: int.tryParse(json['harga_jual']?.toString() ?? ''),
        // conversion: int.tryParse(json['konversi']?.toString() ?? ''),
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
      // 'satuan_jual_id': unitSupplyId,
      // 'satuan_jual': unitSupply,
      // 'harga_jual': sellPrice,
      // 'konversi': conversion,
      'gambar': picture
    };
  }
}

class ItemService extends ChangeNotifier {
  final String baseUrl = '${dotenv.env['API_URL']}/barang';

  bool _isLoading = false;
  bool _hasMoreData = true;
  int _currentPage = 1;
  final int _itemsPerPage = 20;
  final List<Item> _items = [];
  final List<dynamic> _listOption = [];
  final List<dynamic> _dataView = [];
  final List<dynamic> _dataStokGudang = [];

  bool get isLoading => _isLoading;
  bool get hasMoreData => _hasMoreData;
  List<Item> get items => _items;
  List<dynamic> get listOption => _listOption;
  List<dynamic> get dataView => _dataView;
  List<dynamic> get dataStokGudang => _dataStokGudang;

  Future<void> fetchItems(
      {bool isInitialLoad = false,
      String searchQuery = '',
      int? categoryId}) async {
    if (_isLoading || (!_hasMoreData && !isInitialLoad)) return;

    if (isInitialLoad) {
      _currentPage = 1;
      _hasMoreData = true;
      _items.clear();
    }

    _isLoading = true;
    notifyListeners();

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('access_token');

      String url = '$baseUrl?page=$_currentPage&search=$searchQuery&';
      if (categoryId != null) {
        url += 'kategori_barang_id=$categoryId';
      }
      final response = await http.get(Uri.parse(url), headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json'
      });

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        final List<dynamic> dataList = responseData['data']['data'];

        List<Item> newItems =
            dataList.map((item) => Item.fromJson(item)).toList();

        if (newItems.length < _itemsPerPage) {
          _hasMoreData = false;
        }
        _items.addAll(newItems);
        _currentPage++;
      } else {
        throw Exception('Failed to load item');
      }
    } catch (e) {
      throw Exception("Error fetching item: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refetchItems() async {
    _hasMoreData = true;
    await fetchItems(isInitialLoad: true);
  }

  Future<void> addItem(Item newItem, ValueNotifier<bool> isLoading) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('access_token');

      final response = await http.post(Uri.parse(baseUrl),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json'
          },
          body: jsonEncode(newItem.toJson()));

      if (response.statusCode == 200) {
        await refetchItems();
        notifyListeners();

        final responseData = jsonDecode(response.body);
        return responseData['message'];
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to add item');
      }
    } catch (e) {
      throw Exception('Error adding item: $e');
    }
  }

  Future<void> updateItem(
      int? id, Item updatedItem, ValueNotifier<bool> isLoading) async {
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
        await refetchItems();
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

  Future<void> deleteItem(int? id, ValueNotifier<bool> isLoading) async {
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
        await refetchItems();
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

  Future<void> fetchOption(
      {bool isInitialLoad = false, String searchQuery = ''}) async {
    if (_isLoading || (!_hasMoreData && !isInitialLoad)) return;

    if (isInitialLoad) {
      _listOption.clear();
    }

    _isLoading = true;
    notifyListeners();

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('access_token');

      final response = await http.get(Uri.parse('$baseUrl/option'), headers: {
        'Authorization': 'Bearer $token',
      });

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        _listOption.addAll(responseData['data']);
      } else {
        throw Exception('Failed to load item');
      }
    } catch (e) {
      throw Exception("Error fetching barang option: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchFilter(id) async {
    final url = Uri.parse('$baseUrl/filter/$id');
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

  Future<void> fetchStokGudang(barangId, gudangId) async {
    final url = Uri.parse(
        '$baseUrl/stok-gudang?barang_id=$barangId&gudang_id=$gudangId');
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    String token = prefs.getString('access_token').toString();

    try {
      _dataStokGudang.clear();
      notifyListeners();

      final response = await http.get(url, headers: {
        'Authorization': 'Bearer $token',
      });

      final responseData = json.decode(response.body);
      switch (response.statusCode) {
        case 200:
          if (responseData['data'] != null) {
            _dataStokGudang.add(responseData['data']);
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

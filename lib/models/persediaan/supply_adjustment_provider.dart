import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:printing/printing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class SupplyAdjustmentProvider {
  final int? id;
  final String? number;
  final String? note;
  final int? picValue;
  final String? pic;
  final DateTime? date;
  final int? itemId;
  final String? item;
  final String? type;
  final int? qty;
  final int? unitId;
  final String? unit;

  SupplyAdjustmentProvider(
      {this.id,
      this.number,
      this.note,
      this.picValue,
      this.pic,
      this.date,
      this.itemId,
      this.item,
      this.type,
      this.qty,
      this.unitId,
      this.unit});

  factory SupplyAdjustmentProvider.fromJson(Map<String, dynamic> json) {
    return SupplyAdjustmentProvider(
        id: json['id'] as int?,
        number: json['nomor'] ?? '',
        note: json['catatan'] ?? '',
        picValue: json['user_id'] as int?,
        pic: json['penanggung_jawab'] != null
            ? json['penanggung_jawab']['name'] as String?
            : null,
        date: json['tanggal'] != null ? DateTime.parse(json['tanggal']) : null);
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nomor': number,
      'catatan': note,
      'penanggung_jawab': pic,
      'tanggal': date
    };
  }
}

class SupplyAdjustmentProviderService extends ChangeNotifier {
  final String baseUrl = '${dotenv.env['API_URL']}/penyesuaian-persediaan';

  final bool _isLoading = false;
  bool _hasMoreData = true;
  final List<SupplyAdjustmentProvider> _supply = [];
  List<dynamic> _dataList = [];
  List<dynamic> _dataListOpen = [];
  List<dynamic> _dataListPending = [];
  final List<dynamic> _dataView = [];
  final List<dynamic> _tempListBarang = [];

  bool get isLoading => _isLoading;
  bool get hasMoreData => _hasMoreData;
  List<SupplyAdjustmentProvider> get supply => _supply;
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

  Future<void> refetchSupply() async {
    _hasMoreData = true;
  }

  Future<void> downloadAndPrintSupplyAdjustmentPdf(id) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('access_token').toString();

      final url = Uri.parse(
          'https://mjs.tyntech.net/penyesuaian-persediaan/$id/print-pdf');
      final response = await http.get(
        url,
        //     headers: {
        //   'Authorization': 'Bearer $token',
        // }
      );

      if (response.statusCode == 200) {
        final dir = await getTemporaryDirectory();
        final filePath = '${dir.path}/penyesuaian-persediaan_$id.pdf';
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

  Future<void> addSupply(formData) async {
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
      throw Exception('Error simpan adjustment: $e');
    }
  }

  Future<void> updateSupply(int? id, SupplyAdjustmentProvider updatedSupply,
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
        body: jsonEncode(updatedSupply.toJson()),
      );

      if (response.statusCode == 200) {
        await refetchSupply();
        notifyListeners();

        final responseData = jsonDecode(response.body);
        return responseData['message'];
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to update adjustment');
      }
    } catch (e) {
      throw Exception("Error updating adjustment: $e");
    }
  }

  Future<void> deleteSupply(int? id) async {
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
        await refetchSupply();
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

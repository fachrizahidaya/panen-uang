import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:printing/printing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class DistribusiPasgatProvider extends ChangeNotifier {
  final String baseUrl = '${dotenv.env['API_URL']}';

  List<dynamic> _dataList = [];
  final List<dynamic> _dataListOption = [];
  final List<dynamic> _dataListOnprogress = [];
  final List<dynamic> _dataView = [];

  List get dataList => _dataList;
  List get dataListOption => _dataListOption;
  List get dataListOnprogress => _dataListOnprogress;
  List get dataView => _dataView;

  Future<void> getDataList(String endPoint, Map<String, dynamic> params) async {
    final url = Uri.parse('$baseUrl$endPoint').replace(queryParameters: params);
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

  Future<void> downloadAndPrintPdf(String endPoint, int id) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('access_token').toString();

      final url = Uri.parse('https://mjs.tyntech.net/$endPoint/$id/print-pdf');
      final response = await http.get(
        url,
        // headers: {
        //   'Authorization': 'Bearer $token',
        // }
      );

      if (response.statusCode == 200) {
        final dir = await getTemporaryDirectory();
        final filePath = '${dir.path}/$endPoint-$id.pdf';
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

  Future<void> create(String endPoint, formData) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('access_token');

      final response = await http.post(
        Uri.parse('$baseUrl$endPoint'),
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
      throw Exception('Error simpan data: $e');
    }
  }

  Future<void> update(String endPoint, int id, formData) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('access_token');

      final response = await http.patch(
        Uri.parse('$baseUrl$endPoint/$id'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(formData),
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        return responseData['message'];
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Gagal mengubah data');
      }
    } catch (e) {
      throw Exception("Error ubah data: $e");
    }
  }

  Future<void> delete(String endPoint, int id) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('access_token');
      final response = await http.delete(
        Uri.parse('$baseUrl$endPoint/$id'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        return responseData['message'];
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Data gagal dihapus');
      }
    } catch (e) {
      throw Exception("Error hapus data: $e");
    }
  }

  Future<void> getDataView(String endPoint, id) async {
    final url = Uri.parse('$baseUrl$endPoint/$id');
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

  Future<void> getDataListOnprogress(
      String endPoint, Map<String, dynamic> params) async {
    final url = Uri.parse('$baseUrl$endPoint').replace(queryParameters: params);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    String token = prefs.getString('access_token').toString();

    try {
      _dataListOnprogress.clear();
      notifyListeners();

      final response = await http.get(url, headers: {
        'Authorization': 'Bearer $token',
      });

      final responseData = json.decode(response.body);
      switch (response.statusCode) {
        case 200:
          if (responseData['data'] != null) {
            _dataListOnprogress.add(responseData['data']);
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

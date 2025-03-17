import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class TrendingItemService extends ChangeNotifier {
  final String baseUrl = '${dotenv.env['API_URL']}/dashboard/barang-terlaris';

  final bool _isLoading = false;
  DateTime? startDate;
  DateTime? endDate;
  List<Map<String, dynamic>> barangList = [];

  bool get isLoading => _isLoading;

  Future<void> fetchTrendingItem() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('access_token');

      final DateTime now = DateTime.now();

      final String mulaiTanggal = DateTime(now.year, 1, 1)
          .toIso8601String(); // beginning of current month
      final String sampaiTanggal =
          now.toIso8601String().split('T')[0]; // Current date
      String url = '$baseUrl?';
      final queryParams = {
        'mulai_tanggal': mulaiTanggal,
        'sampai_tanggal': sampaiTanggal,
      };
      queryParams.forEach((key, value) {
        url += '&$key=$value';
      });
      final response = await http.get(Uri.parse(url), headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json'
      });
      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);

        startDate = responseData['data']['start_date'] != null
            ? DateTime.parse(responseData['data']['start_date'])
            : null;
        endDate = responseData['data']['end_date'] != null
            ? DateTime.parse(responseData['data']['end_date'])
            : null;
        barangList = (responseData['data']['barang'] as List).map((item) {
          return {
            'id': item['barang']['id'],
            'name': item['barang']['nama'],
            'qty': item['total_qty']
          };
        }).toList();
        notifyListeners();
      } else {
        throw Exception('Failed to load annual sales data');
      }
    } catch (e) {
      throw Exception('Error fetching item: $e');
    }
  }
}

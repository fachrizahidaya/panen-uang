import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class SalesService extends ChangeNotifier {
  final String baseUrl = '${dotenv.env['API_URL']}/dashboard/penjualan';

  final bool _isLoading = false;
  int totalPenjualan = 0;
  int totalLunas = 0;
  int totalBelumDibayar = 0;
  int totalPenjualanBulanan = 0;
  int totalLunasBulanan = 0;
  int totalBelumDibayarBulanan = 0;
  DateTime? startDate;
  DateTime? endDate;
  DateTime? startMonth;
  DateTime? endMonth;

  bool get isLoading => _isLoading;

  Future<void> fetchAnnualSales() async {
    // notifyListeners();
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('access_token');

      final DateTime now = DateTime.now();
      final String mulaiTanggal =
          DateTime(now.year, 1, 1).toIso8601String(); // January 1st
      final String sampaiTanggal = now.toIso8601String(); // Current date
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
        totalPenjualan = responseData['data']['total_penjualan'];
        totalLunas = responseData['data']['total_lunas'];
        totalBelumDibayar = responseData['data']['total_belum_dibayar'];
        startDate = responseData['data']['start_date'] != null
            ? DateTime.parse(responseData['data']['start_date'])
            : null;
        endDate = responseData['data']['end_date'] != null
            ? DateTime.parse(responseData['data']['end_date'])
            : null;
        notifyListeners(); // Notify the UI about the updates
      } else {
        throw Exception('Failed to load annual sales data');
      }
    } catch (e) {
      throw Exception("Error fetching sales: $e");
    }
  }

  Future<void> fetchMonthlySales() async {
    // notifyListeners();
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('access_token');

      final DateTime now = DateTime.now();

      final String mulaiTanggal = DateTime(now.year, now.month, 1)
          .toIso8601String(); // beginning of current month
      final String sampaiTanggal = now.toIso8601String(); // Current date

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
        totalPenjualanBulanan = responseData['data']['total_penjualan'];
        totalLunasBulanan = responseData['data']['total_lunas'];
        totalBelumDibayarBulanan = responseData['data']['total_belum_dibayar'];
        startMonth = responseData['data']['start_date'] != null
            ? DateTime.parse(responseData['data']['start_date'])
            : null;
        endMonth = responseData['data']['end_date'] != null
            ? DateTime.parse(responseData['data']['end_date'])
            : null;
        notifyListeners(); // Notify the UI about the updates
      } else {
        throw Exception('Failed to load annual sales data');
      }
    } catch (e) {
      throw Exception("Error fetching sales: $e");
    }
  }
}

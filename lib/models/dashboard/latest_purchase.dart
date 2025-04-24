import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class LatestPurchase {
  final int? id;
  final String? number;
  final DateTime? date;
  final int? supplierId;
  final String? supplier;
  final int? price;
  final String? status;

  LatestPurchase(
      {this.id,
      this.number,
      this.date,
      this.supplierId,
      this.supplier,
      this.price,
      this.status});

  factory LatestPurchase.fromJson(Map<String, dynamic> json) {
    return LatestPurchase(
      id: json['id'] as int?,
      number: json['nomor'] ?? '',
      supplierId: json['pemasok_id'] as int?,
      supplier: json['pemasok']['nama'] as String,
      date: json['tanggal'] != null ? DateTime.parse(json['tanggal']) : null,
      status: json['status'] as String,
      price: json['total'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nomor': number,
      'pemasok_id': supplierId,
      'pemasok': supplier,
      'tanggal': date,
      'status': status,
      'total': price
    };
  }
}

class LatestPurchaseService extends ChangeNotifier {
  final String baseUrl = '${dotenv.env['API_URL']}/dashboard/pembelian-terkini';

  final bool _isLoading = false;
  final List<LatestPurchase> _latest = [];
  List<dynamic> _dataList = [];

  bool get isLoading => _isLoading;
  List<LatestPurchase> get latest => _latest;
  List<dynamic> get dataList => _dataList;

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
            _dataList = responseData['data'];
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

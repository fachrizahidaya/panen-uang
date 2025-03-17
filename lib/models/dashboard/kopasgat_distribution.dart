import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class KopasgatDistribution {
  final int? id;
  final String? number;
  final DateTime? date;
  final String? type;
  final String? status;

  KopasgatDistribution(
      {this.id, this.number, this.date, this.type, this.status});

  factory KopasgatDistribution.fromJson(Map<String, dynamic> json) {
    return KopasgatDistribution(
      id: json['id'] as int?,
      number: json['nomor'] ?? '',
      date: json['tanggal'] != null ? DateTime.parse(json['tanggal']) : null,
      status: json['status'] as String,
      type: json['tipe'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nomor': number,
      'tanggal': date,
      'status': status,
      'tipe': type
    };
  }
}

class KopasgatDistributionService extends ChangeNotifier {
  final String baseUrl =
      '${dotenv.env['API_URL']}/dashboard/distribusi-kopasgat';

  final bool _isLoading = false;
  final List<KopasgatDistribution> _latest = [];
  List<dynamic> _dataList = [];

  bool get isLoading => _isLoading;
  List<KopasgatDistribution> get latest => _latest;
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

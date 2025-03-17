import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class PaymentCategory {
  final int? value;
  final String? label;

  PaymentCategory({this.value, this.label});

  factory PaymentCategory.fromJson(Map<String, dynamic> json) {
    return PaymentCategory(
        value: json['value'] as int?, label: json['label'] ?? '');
  }

  Map<String, dynamic> toJson() {
    return {'value': value, 'label': label};
  }
}

class PaymentCategoryService extends ChangeNotifier {
  final String baseUrl = '${dotenv.env['API_URL']}/metode-bayar/option';

  bool _isLoading = false;
  bool _hasMoreData = true;
  int _currentPage = 1;
  final int _itemsPerPage = 20;
  final List<PaymentCategory> _payment = [];

  bool get isLoading => _isLoading;
  bool get hasMoreData => _hasMoreData;
  List<PaymentCategory> get payment => _payment;

  Future<void> fetchPayment({
    bool isInitialLoad = false,
  }) async {
    if (_isLoading || (!_hasMoreData && !isInitialLoad)) return;

    if (isInitialLoad) {
      _currentPage = 1;
      _hasMoreData = true;
      _payment.clear();
    }

    _isLoading = true;
    notifyListeners();

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('access_token');

      String url = '$baseUrl?page=$_currentPage';

      final response = await http.get(Uri.parse(url), headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json'
      });

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        final List<dynamic> dataList = responseData['data'];

        List<PaymentCategory> newPayment =
            dataList.map((item) => PaymentCategory.fromJson(item)).toList();

        if (newPayment.length < _itemsPerPage) {
          _hasMoreData = false;
        }
        _payment.addAll(newPayment);
        _currentPage++;
      } else {
        throw Exception('Failed to load payment');
      }
    } catch (e) {
      throw Exception("Error fetching payment: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}

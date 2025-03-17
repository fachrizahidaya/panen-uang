import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class Numbering {
  final int? id;
  final String? name;

  Numbering({
    this.id,
    this.name,
  });

  factory Numbering.fromJson(Map<String, dynamic> json) {
    return Numbering(id: json['id'] as int?, name: json['name'] ?? '');
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name};
  }
}

class NumberingService extends ChangeNotifier {
  final String baseUrl = '${dotenv.env['API_URL']}/numbering';

  bool _isLoading = false;
  bool _hasMoreData = true;
  int _currentPage = 1;
  final int _itemsPerPage = 20;
  final List<Numbering> _numbering = [];

  bool get isLoading => _isLoading;
  bool get hasMoreData => _hasMoreData;
  List<Numbering> get numbering => _numbering;

  Future<void> fetchNumbering(
      {bool isInitialLoad = false, String searchQuery = ''}) async {
    if (_isLoading || (!_hasMoreData && !isInitialLoad)) return;

    if (isInitialLoad) {
      _currentPage = 1;
      _hasMoreData = true;
      _numbering.clear();
    }

    _isLoading = true;
    notifyListeners();

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('access_token');

      final response = await http.get(Uri.parse('$baseUrl?page=$_currentPage'),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json'
          });

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        final List<dynamic> dataList = responseData['data']['data'];

        List<Numbering> newNumbering =
            dataList.map((item) => Numbering.fromJson(item)).toList();

        if (newNumbering.length < _itemsPerPage) {
          _hasMoreData = false;
        }
        _numbering.addAll(newNumbering);
        _currentPage++;
      } else {
        throw Exception('Failed to load penomoran');
      }
    } catch (e) {
      throw Exception("Error fetching penomoran: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refetchNumbering() async {
    _hasMoreData = true;
    await fetchNumbering(isInitialLoad: true);
  }

  Future<void> updateNumbering(int? id, Numbering updatedNumbering,
      ValueNotifier<bool> isLoading) async {
    if (id == null) {
      throw Exception('Attempt error');
    }

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('access_token');

      final response = await http.patch(
        Uri.parse('$baseUrl/$id'), // Adjust endpoint as needed
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(updatedNumbering.toJson()),
      );

      if (response.statusCode == 200) {
        await refetchNumbering();
        notifyListeners();

        final responseData = jsonDecode(response.body);
        return responseData['message'];
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to update penomoran');
      }
    } catch (e) {
      throw Exception("Error updating penomoran: $e");
    }
  }
}

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class Unit {
  final int? id;
  final String? name;

  Unit({
    this.id,
    this.name,
  });

  factory Unit.fromJson(Map<String, dynamic> json) {
    return Unit(id: json['id'] as int?, name: json['nama'] ?? '');
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'nama': name};
  }
}

class UnitService extends ChangeNotifier {
  final String baseUrl = '${dotenv.env['API_URL']}/satuan';

  bool _isLoading = false;
  bool _hasMoreData = true;
  int _currentPage = 1;
  final int _itemsPerPage = 20;
  final List<Unit> _units = [];
  final List<dynamic> _listOption = [];

  bool get isLoading => _isLoading;
  bool get hasMoreData => _hasMoreData;
  List<Unit> get units => _units;
  List<dynamic> get listOption => _listOption;

  Future<void> fetchUnits(
      {bool isInitialLoad = false, String searchQuery = ''}) async {
    if (_isLoading || (!_hasMoreData && !isInitialLoad)) return;

    if (isInitialLoad) {
      _currentPage = 1;
      _hasMoreData = true;
      _units.clear();
    }

    _isLoading = true;
    notifyListeners();

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('access_token');

      final response = await http.get(
          Uri.parse('$baseUrl?page=$_currentPage&search=$searchQuery'),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json'
          });

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);

        final List<dynamic> dataList = responseData['data']['data'];

        List<Unit> newUnits =
            dataList.map((item) => Unit.fromJson(item)).toList();

        if (newUnits.length < _itemsPerPage) {
          _hasMoreData = false;
        }
        _units.addAll(newUnits);
        _currentPage++;
      } else {
        throw Exception('Failed to load units');
      }
    } catch (e) {
      throw Exception("Error fetching unit: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refetchUnits() async {
    _hasMoreData = true;
    await fetchUnits(isInitialLoad: true);
  }

  Future<void> addUnit(Unit newUnit, ValueNotifier<bool> isLoading) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('access_token');

      final response = await http.post(Uri.parse(baseUrl),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json'
          },
          body: jsonEncode(newUnit.toJson()));

      if (response.statusCode == 200) {
        await refetchUnits();
        notifyListeners();

        final responseData = jsonDecode(response.body);
        return responseData['message'];
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to add unit');
      }
    } catch (e) {
      throw Exception('Error adding unit: $e');
    }
  }

  Future<void> updateUnit(
      int? id, Unit updatedUnit, ValueNotifier<bool> isLoading) async {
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
        body: jsonEncode(updatedUnit.toJson()),
      );

      if (response.statusCode == 200) {
        await refetchUnits();
        notifyListeners();

        final responseData = jsonDecode(response.body);
        return responseData['message'];
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to update unit');
      }
    } catch (e) {
      throw Exception("Error updating unit: $e");
    }
  }

  Future<void> deleteUnit(int? id, ValueNotifier<bool> isLoading) async {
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
        await refetchUnits();
        notifyListeners();

        final responseData = jsonDecode(response.body);
        return responseData['message'];
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to delete unit');
      }
    } catch (e) {
      throw Exception("Error deleting unit: $e");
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
        throw Exception('Failed to load unit');
      }
    } catch (e) {
      throw Exception("Error fetching unit option: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}

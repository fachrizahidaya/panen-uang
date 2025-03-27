import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:panen_uang_app/components/layout/top/custom_app_bar.dart';
import 'package:panen_uang_app/components/list-widget/persediaan/warehouse.dart';
import 'package:panen_uang_app/components/sheet/custom_filter_bottom_sheet.dart';
import 'package:panen_uang_app/helpers/auth/role_check.dart';
import 'package:panen_uang_app/models/persediaan/warehouse.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class WarehouseScreen extends StatefulWidget {
  const WarehouseScreen({super.key});

  @override
  State<WarehouseScreen> createState() => _WarehouseScreenState();
}

class _WarehouseScreenState extends State<WarehouseScreen> {
  final WarehouseService _warehouseService = WarehouseService();
  final RoleService _roleService = RoleService();
  final RoleCheck _roleCheck = RoleCheck();

  String _searchQuery = '';

  int? _selectedWarehouseCategoryId;
  bool _canCreate = false;
  bool _canUpdate = false;

  @override
  void initState() {
    super.initState();
    _warehouseService.fetchWarehouses(isInitialLoad: true);
    _initializeRoles();
  }

  Future<void> _initializeRoles() async {
    try {
      await _roleService.fetchRole();
      await _roleCheck.loadRoles();

      setState(() {
        _canCreate = _roleCheck.checkRole("Gudang", "create");
        _canUpdate = _roleCheck.checkRole('Gudang', 'update');
      });
    } catch (e) {
      throw Exception('Error initializing roles: $e');
    }
  }

  void _onSearchChanged(String value) {
    setState(() {
      _searchQuery = value;
    });
    _warehouseService.fetchWarehouses(
        isInitialLoad: true, searchQuery: _searchQuery);
  }

  void setWarehouseCategoryId(int value) {
    _warehouseService.fetchWarehouses(
        isInitialLoad: true, warehouseCategoryId: value);
  }

  Future<List<DropdownMenuItem<int>>> _fetchWarehouseCategoriesOptions(
      String url) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('access_token');

      final response = await http.get(Uri.parse(url), headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json'
      });
      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        final List<dynamic> dataList = responseData['data'];
        return dataList.map((item) {
          return DropdownMenuItem<int>(
            value: item['value'], // Adjust based on API response
            child: Text(item['label']),
          );
        }).toList();
      } else {
        throw Exception('Failed to fetch areas: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load areas');
    }
  }

  void _showFilterBottomSheet(BuildContext context) {
    showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        builder: (context) {
          return CustomFilterBottomSheet(
            title: 'Filter',
            dropdownConfigs: [
              DropdownConfig(
                id: 'kategori',
                hint: 'Select kategori',
                selectedValue: _selectedWarehouseCategoryId,
                fetchDropdownItems: () => _fetchWarehouseCategoriesOptions(
                    '${dotenv.env['API_URL']}/kategori-gudang/option'),
                onChanged: (value) {
                  setState(() {
                    _selectedWarehouseCategoryId = value;
                  });
                },
              )
            ],
            useDateFilter: false,
          );
        });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Gudang',
        onBack: () {
          Navigator.pop(context);
        },
      ),
      body: Container(
        color: const Color(0xFFEBEBEB),
        child: Column(
          children: [
            Padding(
                padding: const EdgeInsets.all(8),
                child: Stack(
                  alignment: Alignment.centerRight,
                  children: [
                    TextField(
                      decoration: InputDecoration(
                          hintText: 'Search',
                          prefixIcon: const Icon(Icons.search),
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none),
                          filled: true,
                          fillColor: Colors.white),
                      onChanged: _onSearchChanged,
                    ),
                    Positioned(
                        right: 8,
                        child: InkWell(
                          onTap: () {
                            _showFilterBottomSheet(context);
                          },
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            child: const Icon(
                              Icons.filter_list,
                              color: Colors.black,
                            ),
                          ),
                        )),
                  ],
                )),
            Expanded(
                child: WarehouseListWidget(
              apiUrl: _warehouseService.baseUrl,
              searchQuery: _searchQuery,
              warehouseCategoryId: _selectedWarehouseCategoryId,
              canUpdate: _canUpdate,
              canCreate: _canCreate,
            ))
          ],
        ),
      ),
    );
  }
}

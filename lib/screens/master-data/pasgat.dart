import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:panen_uang_app/components/layout/top/custom_app_bar.dart';
import 'package:panen_uang_app/components/sheet/custom_filter_bottom_sheet.dart';
import 'package:panen_uang_app/helpers/auth/role_check.dart';
import 'package:panen_uang_app/models/master-data/pasgat.dart';
import 'package:panen_uang_app/components/list-widget/master-data/pasgat.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class PasgatScreen extends StatefulWidget {
  const PasgatScreen({super.key});

  @override
  State<PasgatScreen> createState() => _PasgatScreenState();
}

class _PasgatScreenState extends State<PasgatScreen> {
  final PasgatService _pasgatService = PasgatService();
  final RoleCheck _roleCheck = RoleCheck();
  final RoleService _roleService = RoleService();

  String _searchQuery = '';

  int? _selectedKopasgatId;
  bool _canCreate = false;
  bool _canUpdate = false;

  @override
  void initState() {
    super.initState();
    _pasgatService.fetchPasgats(isInitialLoad: true);
    _initializeRoles();
  }

  Future<void> _initializeRoles() async {
    try {
      await _roleService.fetchRole();
      await _roleCheck.loadRoles();

      setState(() {
        _canCreate = _roleCheck.checkRole("Pasgat", "create");
        _canUpdate = _roleCheck.checkRole('Pasgat', 'update');
      });
    } catch (e) {
      throw Exception('Error initializing roles: $e');
    }
  }

  void _onSearchChanged(String value) {
    setState(() {
      _searchQuery = value;
    });
    _pasgatService.fetchPasgats(isInitialLoad: true, searchQuery: _searchQuery);
  }

  void setKopasgatId(int value) {
    _pasgatService.fetchPasgats(isInitialLoad: true, kopasgatId: value);
  }

  Future<List<DropdownMenuItem<int>>> _fetchKopasgatsOptions(String url) async {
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
        throw Exception('Failed to fetch kopasgats: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load kopasgats');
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
                id: 'kopasgat',
                hint: 'Select kopasgat',
                selectedValue: _selectedKopasgatId,
                fetchDropdownItems: () => _fetchKopasgatsOptions(
                    '${dotenv.env['API_URL']}/kopasgat/option'),
                onChanged: (value) {
                  setState(() {
                    _selectedKopasgatId = value;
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
        title: 'Pasgat',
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
                        onChanged: _onSearchChanged),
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
                child: PasgatListWidget(
              apiUrl: _pasgatService.baseUrl,
              searchQuery: _searchQuery,
              kopasgatId: _selectedKopasgatId,
              canUpdate: _canUpdate,
              canCreate: _canCreate,
            ))
          ],
        ),
      ),
    );
  }
}

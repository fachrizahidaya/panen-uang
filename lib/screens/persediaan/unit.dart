import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/layout/top/custom_app_bar.dart';
import 'package:panen_uang_app/components/list-widget/persediaan/unit.dart';
import 'package:panen_uang_app/helpers/auth/role_check.dart';
import 'package:panen_uang_app/models/persediaan/unit.dart';

class UnitScreen extends StatefulWidget {
  const UnitScreen({super.key});

  @override
  State<UnitScreen> createState() => _UnitScreenState();
}

class _UnitScreenState extends State<UnitScreen> {
  final UnitService _unitService = UnitService();
  String _searchQuery = '';
  final RoleService _roleService = RoleService();
  bool _canCreate = false;
  bool _canUpdate = false;

  @override
  void initState() {
    super.initState();
    _unitService.fetchUnits(isInitialLoad: true);
    _initializeRoles();
  }

  Future<void> _initializeRoles() async {
    try {
      final roleData = await _roleService.fetchRole();
      final roleHelper = RoleCheck(roleData);

      setState(() {
        _canCreate = roleHelper.checkRole("Satuan", "create");
        _canUpdate = roleHelper.checkRole("Satuan", "update");
      });
    } catch (e) {
      throw Exception('Error initializing roles: $e');
    }
  }

  void _onSearchChanged(String value) {
    setState(() {
      _searchQuery = value;
    });
    _unitService.fetchUnits(isInitialLoad: true, searchQuery: _searchQuery);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Satuan',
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
                child: TextField(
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
              ),
              Expanded(
                  child: UnitListWidget(
                apiUrl: _unitService.baseUrl,
                searchQuery: _searchQuery,
                canUpdate: _canUpdate,
                canCreate: _canCreate,
              ))
            ],
          )),
    );
  }
}

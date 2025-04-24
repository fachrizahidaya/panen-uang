import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/list-widget/master-data/courier.dart';
import 'package:panen_uang_app/components/layout/top/custom_app_bar.dart';
import 'package:panen_uang_app/helpers/auth/role_check.dart';
import 'package:panen_uang_app/models/master-data/courier.dart';

class CourierScreen extends StatefulWidget {
  const CourierScreen({super.key});

  @override
  State<CourierScreen> createState() => _CourierScreenState();
}

class _CourierScreenState extends State<CourierScreen> {
  final CourierService _courierFetcher = CourierService();
  final RoleService _roleService = RoleService();
  final RoleCheck _roleCheck = RoleCheck();

  String _searchQuery = '';
  bool _canCreate = false;
  bool _canUpdate = false;

  @override
  void initState() {
    super.initState();
    _courierFetcher.fetchCouriers(isInitialLoad: true);
    _initializeRoles();
  }

  Future<void> _initializeRoles() async {
    try {
      await _roleService.fetchRole();
      await _roleCheck.loadRoles();

      setState(() {
        _canCreate = _roleCheck.checkRole("Kurir", "create");
        _canUpdate = _roleCheck.checkRole('Kurir', 'update');
      });
    } catch (e) {
      throw Exception('Error initializing roles: $e');
    }
  }

  void _onSearchChanged(String value) {
    setState(() {
      _searchQuery = value;
    });
    _courierFetcher.fetchCouriers(
        isInitialLoad: true, searchQuery: _searchQuery);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Kurir',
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
                  child: CourierListWidget(
                apiUrl: _courierFetcher.baseUrl,
                searchQuery: _searchQuery,
                canUpdate: _canUpdate,
                canCreate: _canCreate,
              ))
            ],
          )),
    );
  }
}

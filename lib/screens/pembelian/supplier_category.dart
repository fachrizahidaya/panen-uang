import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/layout/top/custom_app_bar.dart';
import 'package:panen_uang_app/components/list-widget/pembelian/supplier_category.dart';
import 'package:panen_uang_app/helpers/auth/role_check.dart';
import 'package:panen_uang_app/models/pembelian/supplier_category.dart';

class SupplierCategoryScreen extends StatefulWidget {
  const SupplierCategoryScreen({super.key});

  @override
  State<SupplierCategoryScreen> createState() => _SupplierCategoryScreenState();
}

class _SupplierCategoryScreenState extends State<SupplierCategoryScreen> {
  final SupplierCategoryService _supplierCategoryService =
      SupplierCategoryService();
  String _searchQuery = '';
  final RoleService _roleService = RoleService();
  final RoleCheck _roleCheck = RoleCheck();

  bool _canCreate = false;
  bool _canUpdate = false;

  @override
  void initState() {
    super.initState();
    _supplierCategoryService.fetchSupplierCategories(isInitialLoad: true);
    _initializeRoles();
  }

  Future<void> _initializeRoles() async {
    try {
      await _roleService.fetchRole();
      await _roleCheck.loadRoles();

      setState(() {
        _canCreate = _roleCheck.checkRole("Kategori Pemasok", "create");
        _canUpdate = _roleCheck.checkRole("Kategori Pemasok", "update");
      });
    } catch (e) {
      throw Exception('Error initializing roles: $e');
    }
  }

  void _onSearchChanged(String value) {
    setState(() {
      _searchQuery = value;
    });
    _supplierCategoryService.fetchSupplierCategories(
        isInitialLoad: true, searchQuery: _searchQuery);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Kategori Pemasok',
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
                child: SupplierCategoryListWidget(
              apiUrl: _supplierCategoryService.baseUrl,
              searchQuery: _searchQuery,
              canUpdate: _canUpdate,
              canCreate: _canCreate,
            ))
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/layout/top/custom_app_bar.dart';
import 'package:panen_uang_app/components/list-widget/master-data/danjen.dart';
import 'package:panen_uang_app/helpers/auth/role_check.dart';
import 'package:panen_uang_app/models/master-data/danjen.dart';

class DanjenScreen extends StatefulWidget {
  const DanjenScreen({super.key});

  @override
  State<DanjenScreen> createState() => _DanjenScreenState();
}

class _DanjenScreenState extends State<DanjenScreen> {
  final DanjenService _danjenService = DanjenService();
  final RoleService _roleService = RoleService();
  final RoleCheck _roleCheck = RoleCheck();

  String _searchQuery = '';
  bool _canCreate = false;
  bool _canUpdate = false;

  @override
  void initState() {
    super.initState();
    _danjenService.fetchDanjens(isInitialLoad: true);
    _initializeRoles();
  }

  Future<void> _initializeRoles() async {
    try {
      await _roleService.fetchRole();
      await _roleCheck.loadRoles();

      setState(() {
        _canCreate = _roleCheck.checkRole("DanJen", "create");
        _canUpdate = _roleCheck.checkRole("DanJen", "update");
      });
    } catch (e) {
      throw Exception('Error initializing roles: $e');
    }
  }

  void _onSearchChanged(String value) {
    setState(() {
      _searchQuery = value;
    });
    _danjenService.fetchDanjens(isInitialLoad: true, searchQuery: _searchQuery);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'DanJen',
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
                child: DanjenListWidget(
              apiUrl: _danjenService.baseUrl,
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

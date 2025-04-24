import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/layout/top/custom_app_bar.dart';
import 'package:panen_uang_app/components/list-widget/distribusi-pasgat/retur_barang_pasgat.dart';
import 'package:panen_uang_app/helpers/auth/role_check.dart';

class ReturBarangPasgatScreen extends StatefulWidget {
  const ReturBarangPasgatScreen({super.key});

  @override
  State<ReturBarangPasgatScreen> createState() =>
      _ReturBarangPasgatScreenState();
}

class _ReturBarangPasgatScreenState extends State<ReturBarangPasgatScreen> {
  final RoleService _roleService = RoleService();
  final RoleCheck _roleCheck = RoleCheck();

  bool _canCreate = false;

  Future<void> _initializeRoles() async {
    try {
      await _roleService.fetchRole();
      await _roleCheck.loadRoles();

      setState(() {
        _canCreate = _roleCheck.checkRole("/retur-barang-pasgat", "create");
      });
    } catch (e) {
      throw Exception('Error initializing roles: $e');
    }
  }

  @override
  void initState() {
    super.initState();
    _initializeRoles();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Retur Barang',
        onBack: () {
          Navigator.pop(context);
        },
      ),
      body: Container(
        color: const Color(0xFFEBEBEB),
        child: ReturBarangPasgatListWidget(
          canCreate: _canCreate,
        ),
      ),
    );
  }
}

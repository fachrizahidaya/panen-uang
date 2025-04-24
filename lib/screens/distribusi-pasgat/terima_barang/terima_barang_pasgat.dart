import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/layout/top/custom_app_bar.dart';
import 'package:panen_uang_app/components/list-widget/distribusi-pasgat/terima_barang_pasgat.dart';
import 'package:panen_uang_app/helpers/auth/role_check.dart';

class TerimaBarangPasgatScreen extends StatefulWidget {
  const TerimaBarangPasgatScreen({super.key});

  @override
  State<TerimaBarangPasgatScreen> createState() =>
      _TerimaBarangPasgatScreenState();
}

class _TerimaBarangPasgatScreenState extends State<TerimaBarangPasgatScreen> {
  final RoleService _roleService = RoleService();
  final RoleCheck _roleCheck = RoleCheck();

  bool _canCreate = false;

  Future<void> _initializeRoles() async {
    try {
      await _roleService.fetchRole();
      await _roleCheck.loadRoles();

      setState(() {
        _canCreate = _roleCheck.checkRole("Terima Barang", "create");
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
        title: 'Terima Barang',
        onBack: () {
          Navigator.pop(context);
        },
      ),
      body: Container(
        color: const Color(0xFFEBEBEB),
        child: TerimaBarangPasgatListWidget(
          canCreate: _canCreate,
        ),
      ),
    );
  }
}

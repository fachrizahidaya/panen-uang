import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/layout/top/custom_app_bar.dart';
import 'package:panen_uang_app/components/list-widget/distribusi-pasgat/permintaan_barang_pasgat.dart';
import 'package:panen_uang_app/helpers/auth/role_check.dart';

class PermintaanBarangPasgatScreen extends StatefulWidget {
  const PermintaanBarangPasgatScreen({super.key});

  @override
  State<PermintaanBarangPasgatScreen> createState() =>
      _PermintaanBarangPasgatScreenState();
}

class _PermintaanBarangPasgatScreenState
    extends State<PermintaanBarangPasgatScreen> {
  final RoleService _roleService = RoleService();
  final RoleCheck _roleCheck = RoleCheck();

  bool _canCreate = false;

  Future<void> _initializeRoles() async {
    try {
      await _roleService.fetchRole();
      await _roleCheck.loadRoles();

      setState(() {
        _canCreate =
            _roleCheck.checkRole("/permintaan-barang-pasgat", "create");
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
        title: 'Permintaan Barang',
        onBack: () {
          Navigator.pop(context);
        },
      ),
      body: Container(
        color: const Color(0xFFEBEBEB),
        child: PermintaanBarangPasgatListWidget(
          canCreate: _canCreate,
        ),
      ),
    );
  }
}

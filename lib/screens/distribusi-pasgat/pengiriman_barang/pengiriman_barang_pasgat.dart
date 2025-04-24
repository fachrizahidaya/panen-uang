import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/layout/top/custom_app_bar.dart';
import 'package:panen_uang_app/components/list-widget/distribusi-pasgat/pengiriman_barang_pasgat.dart';
import 'package:panen_uang_app/helpers/auth/role_check.dart';

class PengirimanBarangPasgatScreen extends StatefulWidget {
  const PengirimanBarangPasgatScreen({super.key});

  @override
  State<PengirimanBarangPasgatScreen> createState() =>
      _PengirimanBarangPasgatScreenState();
}

class _PengirimanBarangPasgatScreenState
    extends State<PengirimanBarangPasgatScreen> {
  final RoleService _roleService = RoleService();
  final RoleCheck _roleCheck = RoleCheck();

  bool _canCreate = false;

  Future<void> _initializeRoles() async {
    try {
      await _roleService.fetchRole();
      await _roleCheck.loadRoles();

      setState(() {
        _canCreate =
            _roleCheck.checkRole("/pengiriman-barang-pasgat", "create");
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
        title: 'Pengiriman Barang',
        onBack: () {
          Navigator.pop(context);
        },
      ),
      body: Container(
        color: const Color(0xFFEBEBEB),
        child: PengirimanBarangPasgatListWidget(
          canCreate: _canCreate,
        ),
      ),
    );
  }
}

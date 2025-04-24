import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/layout/top/custom_app_bar.dart';
import 'package:panen_uang_app/components/list-widget/penjualan/permintaan_tutup_buku.dart';
import 'package:panen_uang_app/helpers/auth/role_check.dart';

class PermintaanTutupBukuScreen extends StatefulWidget {
  const PermintaanTutupBukuScreen({super.key});

  @override
  State<PermintaanTutupBukuScreen> createState() =>
      _PermintaanTutupBukuScreenState();
}

class _PermintaanTutupBukuScreenState extends State<PermintaanTutupBukuScreen> {
  final RoleService _roleService = RoleService();
  final RoleCheck _roleCheck = RoleCheck();

  bool _canCreate = false;

  Future<void> _initializeRoles() async {
    try {
      await _roleService.fetchRole();
      await _roleCheck.loadRoles();

      setState(() {
        _canCreate = _roleCheck.checkRole("Permintaan Tutup Buku", "create");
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
        title: 'Permintaan Tutup Buku',
        onBack: () {
          Navigator.pop(context);
        },
      ),
      body: Container(
        color: const Color(0xFFEBEBEB),
        child: PermintaanTutupBukuListWidget(
          canCreate: _canCreate,
        ),
      ),
    );
  }
}

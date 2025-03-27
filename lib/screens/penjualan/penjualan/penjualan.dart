import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/layout/top/custom_app_bar.dart';
import 'package:panen_uang_app/components/list-widget/penjualan/penjualan.dart';
import 'package:panen_uang_app/helpers/auth/role_check.dart';

class PenjualanScreen extends StatefulWidget {
  const PenjualanScreen({super.key});

  @override
  State<PenjualanScreen> createState() => _PenjualanScreenState();
}

class _PenjualanScreenState extends State<PenjualanScreen> {
  final RoleService _roleService = RoleService();
  final RoleCheck _roleCheck = RoleCheck();

  bool _canCreate = false;
  bool _canUpdate = false;

  Future<void> _initializeRoles() async {
    try {
      await _roleService.fetchRole();
      await _roleCheck.loadRoles();

      setState(() {
        _canCreate = _roleCheck.checkRole("Penjualan", "create");
        _canUpdate = _roleCheck.checkRole("Penjualan", "update");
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
        title: 'Penjualan',
        onBack: () {
          Navigator.pop(context);
        },
      ),
      body: Container(
        color: const Color(0xFFEBEBEB),
        child: PenjualanListWidget(
          canCreate: _canCreate,
          canUpdate: _canUpdate,
        ),
      ),
    );
  }
}

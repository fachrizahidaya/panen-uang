import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/layout/top/custom_app_bar.dart';
import 'package:panen_uang_app/components/list-widget/penjualan/panen_uang.dart';
import 'package:panen_uang_app/helpers/auth/role_check.dart';

class PanenUangScreen extends StatefulWidget {
  const PanenUangScreen({super.key});

  @override
  State<PanenUangScreen> createState() => _PanenUangScreenState();
}

class _PanenUangScreenState extends State<PanenUangScreen> {
  final RoleService _roleService = RoleService();
  final RoleCheck _roleCheck = RoleCheck();

  bool _canCreate = false;
  bool _canUpdate = false;

  Future<void> _initializeRoles() async {
    try {
      await _roleService.fetchRole();
      await _roleCheck.loadRoles();

      setState(() {
        _canCreate = _roleCheck.checkRole("PanenUang", "create");
        _canUpdate = _roleCheck.checkRole("PanenUang", "update");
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
        title: 'Panen Uang',
        onBack: () {
          Navigator.pop(context);
        },
      ),
      body: Container(
        color: const Color(0xFFEBEBEB),
        child: const PanenUangListWidget(),
      ),
    );
  }
}

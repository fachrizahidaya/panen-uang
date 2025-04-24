import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/layout/top/custom_app_bar.dart';
import 'package:panen_uang_app/components/list-widget/penjualan/tutup_buku.dart';
import 'package:panen_uang_app/helpers/auth/role_check.dart';

class TutupBukuScreen extends StatefulWidget {
  const TutupBukuScreen({super.key});

  @override
  State<TutupBukuScreen> createState() => _TutupBukuScreenState();
}

class _TutupBukuScreenState extends State<TutupBukuScreen> {
  final RoleService _roleService = RoleService();
  final RoleCheck _roleCheck = RoleCheck();

  bool _canCreate = false;

  Future<void> _initializeRoles() async {
    try {
      await _roleService.fetchRole();
      await _roleCheck.loadRoles();

      setState(() {
        _canCreate = _roleCheck.checkRole("Terima Setoran", "create");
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
        title: 'Tutup Buku',
        onBack: () {
          Navigator.pop(context);
        },
      ),
      body: Container(
        color: const Color(0xFFEBEBEB),
        child: TutupBukuListWidget(
          canCreate: _canCreate,
        ),
      ),
    );
  }
}

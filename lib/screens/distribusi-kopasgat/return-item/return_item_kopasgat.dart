import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/layout/top/custom_app_bar.dart';
import 'package:panen_uang_app/components/list-widget/distribusi-kopasgat/return_item_kopasgat.dart';
import 'package:panen_uang_app/helpers/auth/role_check.dart';
import 'package:panen_uang_app/models/distribusi-kopasgat/return_item_kopasgat.dart';

class ReturnItemKopasgatScreen extends StatefulWidget {
  const ReturnItemKopasgatScreen({super.key});

  @override
  State<ReturnItemKopasgatScreen> createState() =>
      _ReturnItemKopasgatScreenState();
}

class _ReturnItemKopasgatScreenState extends State<ReturnItemKopasgatScreen> {
  final ReturnItemKopasgatService _returnItemService =
      ReturnItemKopasgatService();

  final RoleService _roleService = RoleService();
  final RoleCheck _roleCheck = RoleCheck();

  bool _canCreate = false;
  bool _canUpdate = false;

  @override
  void initState() {
    super.initState();
    _returnItemService.fetchReturnItem(isInitialLoad: true);

    _initializeRoles();
  }

  Future<void> _initializeRoles() async {
    try {
      await _roleService.fetchRole();
      await _roleCheck.loadRoles();

      setState(() {
        _canCreate = _roleCheck.checkRole("Retur Barang", "create");
        _canUpdate = _roleCheck.checkRole("Retur Barang", "update");
      });
    } catch (e) {
      throw Exception('Error initializing roles: $e');
    }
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
          child: Column(
            children: [
              Expanded(
                  child: ReturnItemKopasgatListWidget(
                apiUrl: _returnItemService.baseUrl,
                canUpdate: _canUpdate,
                canCreate: _canCreate,
              ))
            ],
          )),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/layout/top/custom_app_bar.dart';
import 'package:panen_uang_app/components/list-widget/distribusi-kopasgat/request_item_kopasgat.dart';
import 'package:panen_uang_app/helpers/auth/role_check.dart';

class RequestItemKopasgatScreen extends StatefulWidget {
  const RequestItemKopasgatScreen({super.key});

  @override
  State<RequestItemKopasgatScreen> createState() =>
      _RequestItemKopasgatScreenState();
}

class _RequestItemKopasgatScreenState extends State<RequestItemKopasgatScreen> {
  final RoleService _roleService = RoleService();
  final RoleCheck _roleCheck = RoleCheck();

  bool _canCreate = false;
  bool _canUpdate = false;

  @override
  void initState() {
    super.initState();
    _initializeRoles();
  }

  Future<void> _initializeRoles() async {
    try {
      await _roleService.fetchRole();
      await _roleCheck.loadRoles();

      setState(() {
        _canCreate = _roleCheck.checkRole("Permintaan Barang", "create");
        _canUpdate = _roleCheck.checkRole("Permintaan Barang", "update");
      });
    } catch (e) {
      throw Exception('Error initializing roles: $e');
    }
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
          child: Column(
            children: [
              Expanded(
                  child: RequestItemKopasgatListWidget(
                canUpdate: _canUpdate,
                canCreate: _canCreate,
              ))
            ],
          )),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/layout/top/custom_app_bar.dart';
import 'package:panen_uang_app/components/list-widget/distribusi-kopasgat/receive_item_kopasgat.dart';
import 'package:panen_uang_app/helpers/auth/role_check.dart';
import 'package:panen_uang_app/models/distribusi-kopasgat/receive_item_kopasgat.dart';

class ReceiveItemKopasgatScreen extends StatefulWidget {
  const ReceiveItemKopasgatScreen({super.key});

  @override
  State<ReceiveItemKopasgatScreen> createState() =>
      _ReceiveItemKopasgatScreenState();
}

class _ReceiveItemKopasgatScreenState extends State<ReceiveItemKopasgatScreen> {
  final ReceiveItemKopasgatService _receiveItemService =
      ReceiveItemKopasgatService();
  final RoleService _roleService = RoleService();
  final RoleCheck _roleCheck = RoleCheck();

  bool _canCreate = false;
  bool _canUpdate = false;

  @override
  void initState() {
    super.initState();
    _receiveItemService.fetchReceiveItem(isInitialLoad: true);
    _initializeRoles();
  }

  Future<void> _initializeRoles() async {
    try {
      await _roleService.fetchRole();
      await _roleCheck.loadRoles();

      setState(() {
        _canCreate = _roleCheck.checkRole("Terima Barang", "create");
        _canUpdate = _roleCheck.checkRole("Terima Barang", "update");
      });
    } catch (e) {
      throw Exception('Error initializing roles: $e');
    }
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
          child: Column(
            children: [
              Expanded(
                  child: ReceiveItemKopasgatListWidget(
                apiUrl: _receiveItemService.baseUrl,
                canUpdate: _canUpdate,
                canCreate: _canCreate,
              ))
            ],
          )),
    );
  }
}

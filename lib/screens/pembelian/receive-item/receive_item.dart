import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/layout/top/custom_app_bar.dart';
import 'package:panen_uang_app/components/list-widget/pembelian/receive_item.dart';
import 'package:panen_uang_app/helpers/auth/role_check.dart';
import 'package:panen_uang_app/models/pembelian/receive_item.dart';

class ReceiveItemScreen extends StatefulWidget {
  const ReceiveItemScreen({super.key});

  @override
  State<ReceiveItemScreen> createState() => _ReceiveItemScreenState();
}

class _ReceiveItemScreenState extends State<ReceiveItemScreen> {
  final ReceiveItemService _receiveItemService = ReceiveItemService();
  int? _selectedSupplierId;
  String? _status;
  DateTime? _beginDate;
  DateTime? _endDate;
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
        _canCreate = _roleCheck.checkRole("Penerimaan Barang", "create");
        _canUpdate = _roleCheck.checkRole("Penerimaan Barang", "update");
      });
    } catch (e) {
      throw Exception('Error initializing roles: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Penerimaan Barang',
        onBack: () {
          Navigator.pop(context);
        },
      ),
      body: Container(
          color: const Color(0xFFEBEBEB),
          child: Column(
            children: [
              Expanded(
                  child: ReceiveItemListWidget(
                apiUrl: _receiveItemService.baseUrl,
                canUpdate: _canUpdate,
                supplierId: _selectedSupplierId,
                status: _status,
                beginDate: _beginDate,
                endDate: _endDate,
                canCreate: _canCreate,
              ))
            ],
          )),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/layout/top/custom_app_bar.dart';
import 'package:panen_uang_app/components/list-widget/persediaan/receive_item_transfer.dart';
import 'package:panen_uang_app/helpers/auth/role_check.dart';
import 'package:panen_uang_app/models/persediaan/receive_item_transfer.dart';

class ReceiveItemTransferScreen extends StatefulWidget {
  const ReceiveItemTransferScreen({super.key});

  @override
  State<ReceiveItemTransferScreen> createState() =>
      _ReceiveItemTransferScreenState();
}

class _ReceiveItemTransferScreenState extends State<ReceiveItemTransferScreen> {
  final ReceiveItemTransferService _receiveItemTransferService =
      ReceiveItemTransferService();
  int? _selectedWarehouseFromId;
  int? _selectedWarehouseToId;
  DateTime? _beginDate;
  DateTime? _endDate;
  final RoleService _roleService = RoleService();
  final RoleCheck _roleCheck = RoleCheck();

  bool _canCreate = false;
  bool _canUpdate = false;

  @override
  void initState() {
    super.initState();
    _receiveItemTransferService.fetchReceiveItemTransfer(isInitialLoad: true);
    _initializeRoles();
  }

  Future<void> _initializeRoles() async {
    try {
      await _roleService.fetchRole();
      await _roleCheck.loadRoles();

      setState(() {
        _canCreate = _roleCheck.checkRole("Terima Pemindahan Barang", "create");
        _canUpdate = _roleCheck.checkRole("Terima Pemindahan Barang", "update");
      });
    } catch (e) {
      throw Exception('Error initializing roles: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Terima Pemindahan Barang',
        onBack: () {
          Navigator.pop(context);
        },
      ),
      body: Container(
        color: const Color(0xFFEBEBEB),
        child: Column(
          children: [
            Expanded(
                child: ReceiveItemTransferListWidget(
              apiUrl: _receiveItemTransferService.baseUrl,
              warehouseFromId: _selectedWarehouseFromId,
              warehouseToId: _selectedWarehouseToId,
              canUpdate: _canUpdate,
              beginDate: _beginDate,
              endDate: _endDate,
              canCreate: _canCreate,
            ))
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/layout/top/custom_app_bar.dart';
import 'package:panen_uang_app/components/list-widget/persediaan/item_transfer.dart';
import 'package:panen_uang_app/helpers/auth/role_check.dart';
import 'package:panen_uang_app/models/persediaan/item.dart';
import 'package:panen_uang_app/models/persediaan/item_transfer.dart';
import 'package:panen_uang_app/models/persediaan/unit.dart';
import 'package:panen_uang_app/models/persediaan/warehouse.dart';

class ItemTransferScreen extends StatefulWidget {
  const ItemTransferScreen({super.key});

  @override
  State<ItemTransferScreen> createState() => _ItemTransferScreenState();
}

class _ItemTransferScreenState extends State<ItemTransferScreen> {
  final ItemTransferService _itemTransferService = ItemTransferService();

  List<Item> items = [];
  List<Warehouse> warehouses = [];
  List<Unit> units = [];
  int? _selectedWarehouseFromId;
  int? _selectedWarehouseToId;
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
    _itemTransferService.fetchItemTransfer(isInitialLoad: true);
    _initializeRoles();
  }

  Future<void> _initializeRoles() async {
    try {
      await _roleService.fetchRole();
      await _roleCheck.loadRoles();

      setState(() {
        _canCreate = _roleCheck.checkRole("Pemindahan Barang", "create");
        _canUpdate = _roleCheck.checkRole("Pemindahan Barang", "update");
      });
    } catch (e) {
      throw Exception('Error initializing roles: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Pemindahan Barang',
        onBack: () {
          Navigator.pop(context);
        },
      ),
      body: Container(
        color: const Color(0xFFEBEBEB),
        child: Column(
          children: [
            Expanded(
                child: ItemTransferListWidget(
              apiUrl: _itemTransferService.baseUrl,
              warehouseFromId: _selectedWarehouseFromId,
              warehouseToId: _selectedWarehouseToId,
              status: _status,
              beginDate: _beginDate,
              endDate: _endDate,
              canUpdate: _canUpdate,
              canCreate: _canCreate,
            ))
          ],
        ),
      ),
    );
  }
}

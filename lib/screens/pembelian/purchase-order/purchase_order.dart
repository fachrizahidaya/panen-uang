import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/layout/top/custom_app_bar.dart';
import 'package:panen_uang_app/components/list-widget/pembelian/purchase_order.dart';
import 'package:panen_uang_app/helpers/auth/role_check.dart';
import 'package:panen_uang_app/models/pembelian/purchase_order.dart';

class PurchaseOrderScreen extends StatefulWidget {
  const PurchaseOrderScreen({super.key});

  @override
  State<PurchaseOrderScreen> createState() => _PurchaseOrderScreenState();
}

class _PurchaseOrderScreenState extends State<PurchaseOrderScreen> {
  final PurchaseOrderService _purchaseOrderService = PurchaseOrderService();

  int? _selectedSupplierId;
  String? _status;
  DateTime? _beginDate;
  DateTime? _endDate;
  DateTime? _beginDueDate;
  DateTime? _endDueDate;
  final RoleService _roleService = RoleService();
  bool _canCreate = false;
  bool _canUpdate = false;

  @override
  void initState() {
    super.initState();
    _purchaseOrderService.fetchPurchaseOrder(isInitialLoad: true);
    _initializeRoles();
  }

  Future<void> _initializeRoles() async {
    try {
      final roleData = await _roleService.fetchRole();
      final roleHelper = RoleCheck(roleData);

      setState(() {
        _canCreate = roleHelper.checkRole("Pesanan Pembelian", "create");
        _canUpdate = roleHelper.checkRole("Pesanan Pembelian", "update");
      });
    } catch (e) {
      throw Exception('Error initializing roles: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Pesanan Pembelian',
        onBack: () {
          Navigator.pop(context);
        },
      ),
      body: Container(
          color: const Color(0xFFEBEBEB),
          child: Column(
            children: [
              Expanded(
                  child: PurchaseOrderListWidget(
                apiUrl: _purchaseOrderService.baseUrl,
                supplierId: _selectedSupplierId,
                status: _status,
                beginDate: _beginDate,
                endDate: _endDate,
                beginDueDate: _beginDueDate,
                endDueDate: _endDueDate,
                canUpdate: _canUpdate,
                canCreate: _canCreate,
              ))
            ],
          )),
    );
  }
}

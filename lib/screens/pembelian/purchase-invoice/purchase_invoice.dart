import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/layout/top/custom_app_bar.dart';
import 'package:panen_uang_app/components/list-widget/pembelian/purchase_invoice.dart';
import 'package:panen_uang_app/helpers/auth/role_check.dart';
import 'package:panen_uang_app/models/pembelian/purchase_invoice.dart';
import 'package:panen_uang_app/models/pembelian/supplier.dart';
import 'package:panen_uang_app/models/persediaan/item.dart';
import 'package:panen_uang_app/models/persediaan/unit.dart';

class PurchaseInvoiceScreen extends StatefulWidget {
  const PurchaseInvoiceScreen({super.key});

  @override
  State<PurchaseInvoiceScreen> createState() => _PurchaseInvoiceScreenState();
}

class _PurchaseInvoiceScreenState extends State<PurchaseInvoiceScreen> {
  final PurchaseInvoiceService _purchaseInvoiceService =
      PurchaseInvoiceService();
  List<Supplier> suppliers = [];
  List<Item> items = [];
  List<Unit> units = [];
  int? _selectedSupplierId;
  String? _status;
  DateTime? _beginDate;
  DateTime? _endDate;
  DateTime? _beginDueDate;
  DateTime? _endDueDate;
  final RoleService _roleService = RoleService();
  final RoleCheck _roleCheck = RoleCheck();

  bool _canCreate = false;
  bool _canUpdate = false;

  @override
  void initState() {
    super.initState();
    _purchaseInvoiceService.fetchPurchaseInvoice(isInitialLoad: true);
    _initializeRoles();
  }

  Future<void> _initializeRoles() async {
    try {
      await _roleService.fetchRole();
      await _roleCheck.loadRoles();

      setState(() {
        _canCreate = _roleCheck.checkRole("Faktur Pembelian", "create");
        _canUpdate = _roleCheck.checkRole("Faktur Pembelian", "update");
      });
    } catch (e) {
      throw Exception('Error initializing roles: $e');
    }
  }

  void setSupplierId(int value) {
    _purchaseInvoiceService.fetchPurchaseInvoice(
        isInitialLoad: true, supplierId: value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Faktur Pembelian',
        onBack: () {
          Navigator.pop(context);
        },
      ),
      body: Container(
          color: const Color(0xFFEBEBEB),
          child: Column(
            children: [
              Expanded(
                  child: PurchaseInvoiceListWidget(
                apiUrl: _purchaseInvoiceService.baseUrl,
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

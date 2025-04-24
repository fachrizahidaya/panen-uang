import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/layout/top/custom_app_bar.dart';
import 'package:panen_uang_app/components/list-widget/pembelian/purchase_payment.dart';
import 'package:panen_uang_app/helpers/auth/role_check.dart';
import 'package:panen_uang_app/models/pembelian/purchase_payment.dart';

class PurchasePaymentScreen extends StatefulWidget {
  const PurchasePaymentScreen({super.key});

  @override
  State<PurchasePaymentScreen> createState() => _PurchasePaymentScreenState();
}

class _PurchasePaymentScreenState extends State<PurchasePaymentScreen> {
  final PurchasePaymentService _purchasePaymentService =
      PurchasePaymentService();
  int? _selectedSupplierId;
  DateTime? _beginDate;
  DateTime? _endDate;
  final RoleService _roleService = RoleService();
  final RoleCheck _roleCheck = RoleCheck();

  bool _canCreate = false;
  bool _canUpdate = false;

  @override
  void initState() {
    super.initState();
    _purchasePaymentService.fetchPurchasePayment(isInitialLoad: true);
    _initializeRoles();
  }

  Future<void> _initializeRoles() async {
    try {
      await _roleService.fetchRole();
      await _roleCheck.loadRoles();

      setState(() {
        _canCreate = _roleCheck.checkRole("Pembayaran Pembelian", "create");
        _canUpdate = _roleCheck.checkRole("Pembayaran Pembelian", "update");
      });
    } catch (e) {
      throw Exception('Error initializing roles: $e');
    }
  }

  void setSupplierId(int value) {
    _purchasePaymentService.fetchPurchasePayment(
        isInitialLoad: true, supplierId: value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Pembayaran Pembelian',
        onBack: () {
          Navigator.pop(context);
        },
      ),
      body: Container(
          color: const Color(0xFFEBEBEB),
          child: Column(
            children: [
              Expanded(
                  child: PurchasePaymentListWidget(
                apiUrl: _purchasePaymentService.baseUrl,
                supplierId: _selectedSupplierId,
                beginDate: _beginDate,
                endDate: _endDate,
                canUpdate: _canUpdate,
                canCreate: _canCreate,
              ))
            ],
          )),
    );
  }
}

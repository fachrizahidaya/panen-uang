import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/layout/top/custom_app_bar.dart';
import 'package:panen_uang_app/components/list-widget/persediaan/supply_adjustment.dart';
import 'package:panen_uang_app/helpers/auth/role_check.dart';
import 'package:panen_uang_app/models/persediaan/supply_adjustment.dart';

class SupplyAdjustmentScreen extends StatefulWidget {
  const SupplyAdjustmentScreen({super.key});

  @override
  State<SupplyAdjustmentScreen> createState() => _SupplyAdjustmentScreenState();
}

class _SupplyAdjustmentScreenState extends State<SupplyAdjustmentScreen> {
  final SupplyAdjustmentService _supplyAdjustmentService =
      SupplyAdjustmentService();

  int? _selectedUserId;
  DateTime? _beginDate;
  DateTime? _endDate;
  final RoleService _roleService = RoleService();
  final RoleCheck _roleCheck = RoleCheck();

  bool _canCreate = false;
  bool _canUpdate = false;

  @override
  void initState() {
    super.initState();
    _supplyAdjustmentService.fetchSupplyAdjustment(isInitialLoad: true);
    _initializeRoles();
  }

  Future<void> _initializeRoles() async {
    try {
      await _roleService.fetchRole();
      await _roleCheck.loadRoles();

      setState(() {
        _canCreate = _roleCheck.checkRole("Penyesuaian Persediaan", "create");
        _canUpdate = _roleCheck.checkRole("Penyesuaian Persediaan", "update");
      });
    } catch (e) {
      throw Exception('Error initializing roles: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Penyesuaian Persediaan',
        onBack: () {
          Navigator.pop(context);
        },
      ),
      body: Container(
        color: const Color(0xFFEBEBEB),
        child: Column(
          children: [
            Expanded(
                child: SupplyAdjustmentListWidget(
              apiUrl: _supplyAdjustmentService.baseUrl,
              userId: _selectedUserId,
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

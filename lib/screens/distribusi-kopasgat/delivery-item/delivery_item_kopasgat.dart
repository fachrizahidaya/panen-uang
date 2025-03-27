import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/layout/top/custom_app_bar.dart';
import 'package:panen_uang_app/components/list-widget/distribusi-kopasgat/delivery_item_kopasgat.dart';
import 'package:panen_uang_app/helpers/auth/role_check.dart';
import 'package:panen_uang_app/models/distribusi-kopasgat/delivery_item_kopasgat.dart';

class DeliveryItemKopasgatScreen extends StatefulWidget {
  const DeliveryItemKopasgatScreen({super.key});

  @override
  State<DeliveryItemKopasgatScreen> createState() =>
      _DeliveryItemKopasgatScreenState();
}

class _DeliveryItemKopasgatScreenState
    extends State<DeliveryItemKopasgatScreen> {
  final DeliveryItemKopasgatService _deliveryItemService =
      DeliveryItemKopasgatService();
  final RoleService _roleService = RoleService();
  final RoleCheck _roleCheck = RoleCheck();

  bool _canCreate = false;
  bool _canUpdate = false;

  @override
  void initState() {
    super.initState();
    _deliveryItemService.fetchDeliveryItem(isInitialLoad: true);
    _initializeRoles();
  }

  Future<void> _initializeRoles() async {
    try {
      await _roleService.fetchRole();
      await _roleCheck.loadRoles();

      setState(() {
        _canCreate = _roleCheck.checkRole("Pengiriman Barang", "create");
        _canUpdate = _roleCheck.checkRole("Pengiriman Barang", "update");
      });
    } catch (e) {
      throw Exception('Error initializing roles: $e');
    }
  }

  void setKopasgatId(int value) {
    _deliveryItemService.fetchDeliveryItem(
        isInitialLoad: true, kopasgatId: value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Pengiriman Barang',
        onBack: () {
          Navigator.pop(context);
        },
      ),
      body: Container(
          color: const Color(0xFFEBEBEB),
          child: Column(
            children: [
              Expanded(
                  child: DeliveryItemKopasgatListWidget(
                canUpdate: _canUpdate,
                canCreate: _canCreate,
              ))
            ],
          )),
    );
  }
}

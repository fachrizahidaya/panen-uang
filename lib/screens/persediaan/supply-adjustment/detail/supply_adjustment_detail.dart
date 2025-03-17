import 'package:flutter/material.dart';
import 'package:panen_uang_app/models/persediaan/supply_adjustment.dart';
import 'package:panen_uang_app/screens/persediaan/supply-adjustment/detail/tab_information.dart';
import 'package:panen_uang_app/screens/persediaan/supply-adjustment/detail/tab_list_item.dart';

class SupplyAdjustmentDetailScreen extends StatefulWidget {
  final String supplyAdjustmentId;
  const SupplyAdjustmentDetailScreen(
      {super.key, required this.supplyAdjustmentId});

  @override
  State<SupplyAdjustmentDetailScreen> createState() =>
      _SupplyAdjustmentDetailScreenState();
}

class _SupplyAdjustmentDetailScreenState
    extends State<SupplyAdjustmentDetailScreen> {
  final SupplyAdjustmentService _supplyAdjustmentService =
      SupplyAdjustmentService();
  late List<dynamic> supplyAdjustmentData = [];

  Future<void> _getDataView() async {
    await _supplyAdjustmentService.getDataView(widget.supplyAdjustmentId);

    setState(() {
      supplyAdjustmentData = _supplyAdjustmentService.dataView;
    });
  }

  @override
  void initState() {
    super.initState();
    _getDataView();
  }

  @override
  Widget build(BuildContext context) {
    final List<dynamic> data = supplyAdjustmentData;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Penyesuaian Persediaan'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Informasi'),
              Tab(text: 'Daftar Barang'),
            ],
            labelStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.w400),
          ),
        ),
        body: Column(
          children: [
            Expanded(
              child: TabBarView(
                children: [
                  TabInformation(data: data),
                  TabListItem(data: data),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

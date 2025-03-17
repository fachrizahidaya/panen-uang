import 'package:flutter/material.dart';
import 'package:panen_uang_app/models/pembelian/receive_item.dart';
import 'package:panen_uang_app/screens/pembelian/receive-item/detail/tab_information.dart';
import 'package:panen_uang_app/screens/pembelian/receive-item/detail/tab_invoice.dart';
import 'package:panen_uang_app/screens/pembelian/receive-item/detail/tab_item_list.dart';

class ReceiveItemDetailScreen extends StatefulWidget {
  final String receiveItemId;

  const ReceiveItemDetailScreen({super.key, required this.receiveItemId});

  @override
  State<ReceiveItemDetailScreen> createState() =>
      _ReceiveItemDetailScreenState();
}

class _ReceiveItemDetailScreenState extends State<ReceiveItemDetailScreen> {
  final ReceiveItemService _receiveItemService = ReceiveItemService();
  late List<dynamic> receiveItemData = [];

  Future<void> _getDataView() async {
    await _receiveItemService.getDataView(widget.receiveItemId);

    setState(() {
      receiveItemData = _receiveItemService.dataView;
    });
  }

  @override
  void initState() {
    super.initState();
    _getDataView();
  }

  @override
  Widget build(BuildContext context) {
    final List<dynamic> data = receiveItemData;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Penerimaan Barang'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Informasi'),
              Tab(text: 'Daftar Barang'),
              Tab(text: 'Faktur'),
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
                  TabItemList(data: data),
                  TabInvoice(data: data),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

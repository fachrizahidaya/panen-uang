import 'package:flutter/material.dart';
import 'package:panen_uang_app/models/persediaan/item_transfer.dart';
import 'package:panen_uang_app/screens/persediaan/item-transfer/detail/tab_history.dart';
import 'package:panen_uang_app/screens/persediaan/item-transfer/detail/tab_information.dart';
import 'package:panen_uang_app/screens/persediaan/item-transfer/detail/tab_item_list.dart';

class ItemTransferDetailScreen extends StatefulWidget {
  final String itemTransferId;

  const ItemTransferDetailScreen({super.key, required this.itemTransferId});

  @override
  State<ItemTransferDetailScreen> createState() =>
      _ItemTransferDetailScreenState();
}

class _ItemTransferDetailScreenState extends State<ItemTransferDetailScreen> {
  final ItemTransferService _itemTransferService = ItemTransferService();
  late List<dynamic> itemTransferData = [];

  Future<void> _getDataView() async {
    await _itemTransferService.getDataView(widget.itemTransferId);

    setState(() {
      itemTransferData = _itemTransferService.dataView;
    });
  }

  @override
  void initState() {
    super.initState();
    _getDataView();
  }

  @override
  Widget build(BuildContext context) {
    final List<dynamic> data = itemTransferData;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Pemindahan Barang'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Informasi'),
              Tab(text: 'Daftar Barang'),
              Tab(text: 'Histori Terima Barang'),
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
                  TabHistory(data: data)
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

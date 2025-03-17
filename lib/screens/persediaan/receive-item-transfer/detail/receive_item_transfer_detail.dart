import 'package:flutter/material.dart';
import 'package:panen_uang_app/models/persediaan/receive_item_transfer.dart';
import 'package:panen_uang_app/screens/persediaan/receive-item-transfer/detail/tab_information.dart';
import 'package:panen_uang_app/screens/persediaan/receive-item-transfer/detail/tab_item_list.dart';

class ReceiveItemTransferDetailScreen extends StatefulWidget {
  final String receiveItemTransferId;

  const ReceiveItemTransferDetailScreen(
      {super.key, required this.receiveItemTransferId});

  @override
  State<ReceiveItemTransferDetailScreen> createState() =>
      _ReceiveItemTransferDetailScreenState();
}

class _ReceiveItemTransferDetailScreenState
    extends State<ReceiveItemTransferDetailScreen> {
  final ReceiveItemTransferService _receiveItemTransferService =
      ReceiveItemTransferService();
  late List<dynamic> receiveItemTransferData = [];

  Future<void> _getDataView() async {
    await _receiveItemTransferService.getDataView(widget.receiveItemTransferId);

    setState(() {
      receiveItemTransferData = _receiveItemTransferService.dataView;
    });
  }

  @override
  void initState() {
    super.initState();
    _getDataView();
  }

  @override
  Widget build(BuildContext context) {
    final List<dynamic> data = receiveItemTransferData;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Terima Pemindahan Barang'),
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
                  TabItemList(data: data),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

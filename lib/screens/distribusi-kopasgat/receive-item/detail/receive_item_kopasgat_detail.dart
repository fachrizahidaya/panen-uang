import 'package:flutter/material.dart';
import 'package:panen_uang_app/models/distribusi-kopasgat/receive_item_kopasgat.dart';
import 'package:panen_uang_app/screens/distribusi-kopasgat/receive-item/detail/tab_information.dart';
import 'package:panen_uang_app/screens/distribusi-kopasgat/receive-item/detail/tab_item_list.dart';

class ReceiveItemKopasgatDetailScreen extends StatefulWidget {
  final String receiveItemId;

  const ReceiveItemKopasgatDetailScreen(
      {super.key, required this.receiveItemId});

  @override
  State<ReceiveItemKopasgatDetailScreen> createState() =>
      _ReceiveItemKopasgatDetailScreenState();
}

class _ReceiveItemKopasgatDetailScreenState
    extends State<ReceiveItemKopasgatDetailScreen> {
  final ReceiveItemKopasgatService _receiveItemService =
      ReceiveItemKopasgatService();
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
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Terima Barang'),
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

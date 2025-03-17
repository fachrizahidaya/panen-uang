import 'package:flutter/material.dart';
import 'package:panen_uang_app/models/distribusi-kopasgat/return_item_kopasgat.dart';
import 'package:panen_uang_app/screens/distribusi-kopasgat/return-item/detail/tab_item_list.dart';
import 'package:panen_uang_app/screens/distribusi-kopasgat/return-item/detail/tab_information.dart';

class ReturnItemKopasgatDetailScreen extends StatefulWidget {
  final String returnItemId;

  const ReturnItemKopasgatDetailScreen({super.key, required this.returnItemId});

  @override
  State<ReturnItemKopasgatDetailScreen> createState() =>
      _ReturnItemKopasgatDetailScreenState();
}

class _ReturnItemKopasgatDetailScreenState
    extends State<ReturnItemKopasgatDetailScreen> {
  final ReturnItemKopasgatService _returnItemService =
      ReturnItemKopasgatService();
  late List<dynamic> returnItemData = [];

  Future<void> _getDataView() async {
    await _returnItemService.getDataView(widget.returnItemId);

    setState(() {
      returnItemData = _returnItemService.dataView;
    });
  }

  @override
  void initState() {
    super.initState();
    _getDataView();
  }

  @override
  Widget build(BuildContext context) {
    final List<dynamic> data = returnItemData;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Retur Barang'),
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

import 'package:flutter/material.dart';
import 'package:panen_uang_app/models/distribusi-kopasgat/request_item_kopasgat.dart';
import 'package:panen_uang_app/screens/distribusi-kopasgat/request-item/detail/tab_history.dart';
import 'package:panen_uang_app/screens/distribusi-kopasgat/request-item/detail/tab_information.dart';
import 'package:panen_uang_app/screens/distribusi-kopasgat/request-item/detail/tab_item_list.dart';

class RequestItemKopasgatDetailScreen extends StatefulWidget {
  final String requestItemId;

  const RequestItemKopasgatDetailScreen(
      {super.key, required this.requestItemId});

  @override
  State<RequestItemKopasgatDetailScreen> createState() =>
      _RequestItemKopasgatDetailScreenState();
}

class _RequestItemKopasgatDetailScreenState
    extends State<RequestItemKopasgatDetailScreen> {
  final RequestItemKopasgatService _requestItemService =
      RequestItemKopasgatService();
  late List<dynamic> requestItemData = [];

  Future<void> _getDataView() async {
    await _requestItemService.getDataView(widget.requestItemId);

    setState(() {
      requestItemData = _requestItemService.dataView;
    });
  }

  @override
  void initState() {
    super.initState();
    _getDataView();
  }

  @override
  Widget build(BuildContext context) {
    final List<dynamic> data = requestItemData;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Permintaan Barang'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Informasi'),
              Tab(text: 'Daftar Barang'),
              Tab(text: 'Histori Pengiriman'),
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

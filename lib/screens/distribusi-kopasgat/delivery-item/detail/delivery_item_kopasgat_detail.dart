import 'package:flutter/material.dart';
import 'package:panen_uang_app/models/distribusi-kopasgat/delivery_item_kopasgat.dart';
import 'package:panen_uang_app/screens/distribusi-kopasgat/delivery-item/detail/tab_history.dart';
import 'package:panen_uang_app/screens/distribusi-kopasgat/delivery-item/detail/tab_information.dart';
import 'package:panen_uang_app/screens/distribusi-kopasgat/delivery-item/detail/tab_item_list.dart';

class DeliveryItemKopasgatDetailScreen extends StatefulWidget {
  final String deliveryItemId;

  const DeliveryItemKopasgatDetailScreen(
      {super.key, required this.deliveryItemId});

  @override
  State<DeliveryItemKopasgatDetailScreen> createState() =>
      _DeliveryItemKopasgatDetailScreenState();
}

class _DeliveryItemKopasgatDetailScreenState
    extends State<DeliveryItemKopasgatDetailScreen> {
  final DeliveryItemKopasgatService _deliveryItemService =
      DeliveryItemKopasgatService();
  late List<dynamic> deliveryItemData = [];

  Future<void> _getDataView() async {
    await _deliveryItemService.getDataView(widget.deliveryItemId);

    setState(() {
      deliveryItemData = _deliveryItemService.dataView;
    });
  }

  @override
  void initState() {
    super.initState();
    _getDataView();
  }

  @override
  Widget build(BuildContext context) {
    final List<dynamic> data = deliveryItemData;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Pengiriman Barang'),
          bottom: const TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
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

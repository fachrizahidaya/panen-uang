import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/models/persediaan/item_provider.dart';
import 'package:panen_uang_app/screens/persediaan/item/detail/tab_information.dart';
import 'package:panen_uang_app/screens/persediaan/item/detail/tab_mutasi.dart';
import 'package:panen_uang_app/screens/persediaan/item/detail/tab_purchase.dart';
import 'package:panen_uang_app/screens/persediaan/item/detail/tab_stok.dart';
import 'package:panen_uang_app/screens/persediaan/item/detail/tab_supply_sales.dart';

class ItemDetailScreen extends StatefulWidget {
  final String itemId;
  const ItemDetailScreen({super.key, required this.itemId});

  @override
  State<ItemDetailScreen> createState() => _ItemDetailScreenState();
}

class _ItemDetailScreenState extends State<ItemDetailScreen> {
  final ItemProviderService _itemService = ItemProviderService();
  late List<dynamic> itemData = [];

  Future<void> _getDataView() async {
    await _itemService.getDataView(widget.itemId);

    setState(() {
      itemData = _itemService.dataView;
    });
  }

  @override
  void initState() {
    super.initState();
    _getDataView();
  }

  @override
  Widget build(BuildContext context) {
    final List<dynamic> data = itemData;

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Barang'),
          bottom: const TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(text: 'Informasi'),
              Tab(text: 'Informasi Beli'),
              Tab(text: 'Satuan Jual & Persediaan'),
              Tab(text: 'Stok Barang'),
            ],
            labelStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.w400),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: GestureDetector(
                onTap: null,
                child: Text(
                  'Simpan',
                  style: TextStyle(
                      color: CustomTheme().colors('base'),
                      fontSize: CustomTheme().fontSize('md'),
                      fontWeight: CustomTheme().fontWeight('bold')),
                ),
              ),
            )
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: TabBarView(
                children: [
                  TabInformation(data: data),
                  TabPurchase(
                    data: data,
                  ),
                  TabSupplySales(data: data),
                  TabStok(data: data),
                  // TabMutasi(
                  //   data: data,
                  // )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

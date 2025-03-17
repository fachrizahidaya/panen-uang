import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/helpers/helper.dart';
import 'package:panen_uang_app/models/pembelian/purchase_order.dart';
import 'package:panen_uang_app/screens/pembelian/purchase-order/detail/tab_information.dart';
import 'package:panen_uang_app/screens/pembelian/purchase-order/detail/tab_item_list.dart';

class PurchaseOrderDetailScreen extends StatefulWidget {
  final String purchaseOrderId;

  const PurchaseOrderDetailScreen({super.key, required this.purchaseOrderId});

  @override
  State<PurchaseOrderDetailScreen> createState() =>
      _PurchaseOrderDetailScreenState();
}

class _PurchaseOrderDetailScreenState extends State<PurchaseOrderDetailScreen> {
  final PurchaseOrderService _purchaseOrderService = PurchaseOrderService();
  late List<dynamic> purchaseOrderData = [];

  Future<void> _getDataView() async {
    await _purchaseOrderService.getDataView(widget.purchaseOrderId);

    setState(() {
      purchaseOrderData = _purchaseOrderService.dataView;
    });
  }

  @override
  void initState() {
    super.initState();
    _getDataView();
  }

  @override
  Widget build(BuildContext context) {
    final List<dynamic> data = purchaseOrderData;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Pesanan Pembelian'),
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
            data.isNotEmpty
                ? Container(
                    color: Colors.white,
                    width: double.maxFinite,
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Subtotal',
                              style: TextStyle(
                                fontSize: CustomTheme().fontSize('lg'),
                                fontWeight:
                                    CustomTheme().fontWeight('semibold'),
                              ),
                            ),
                            Text(
                              Helper().currencyFormat(data[0]['subtotal']),
                              style: TextStyle(
                                fontSize: CustomTheme().fontSize('lg'),
                                fontWeight:
                                    CustomTheme().fontWeight('semibold'),
                              ),
                            ),
                          ],
                        ),
                        CustomTheme().vGap('sm'),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Diskon',
                              style: TextStyle(
                                fontSize: CustomTheme().fontSize('lg'),
                                fontWeight:
                                    CustomTheme().fontWeight('semibold'),
                              ),
                            ),
                            Text(
                              Helper().currencyFormat(data[0]['diskon']),
                              style: TextStyle(
                                fontSize: CustomTheme().fontSize('lg'),
                                fontWeight:
                                    CustomTheme().fontWeight('semibold'),
                              ),
                            ),
                          ],
                        ),
                        CustomTheme().vGap('sm'),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Total',
                              style: TextStyle(
                                fontSize: CustomTheme().fontSize('lg'),
                                fontWeight:
                                    CustomTheme().fontWeight('semibold'),
                              ),
                            ),
                            Text(
                              Helper().currencyFormat(data[0]['total']),
                              style: TextStyle(
                                fontSize: CustomTheme().fontSize('lg'),
                                fontWeight:
                                    CustomTheme().fontWeight('semibold'),
                              ),
                            ),
                          ],
                        )
                      ],
                    ),
                  )
                : Container()
          ],
        ),
      ),
    );
  }
}

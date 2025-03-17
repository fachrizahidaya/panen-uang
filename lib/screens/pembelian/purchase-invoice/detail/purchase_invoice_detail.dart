import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/helpers/helper.dart';
import 'package:panen_uang_app/models/pembelian/purchase_invoice.dart';
import 'package:panen_uang_app/screens/pembelian/purchase-invoice/detail/tab_information.dart';
import 'package:panen_uang_app/screens/pembelian/purchase-invoice/detail/tab_item_list.dart';
import 'package:panen_uang_app/screens/pembelian/purchase-invoice/detail/tab_payment.dart';

class PurchaseInvoiceDetailScreen extends StatefulWidget {
  final String purchaseInvoiceId;

  const PurchaseInvoiceDetailScreen(
      {super.key, required this.purchaseInvoiceId});

  @override
  State<PurchaseInvoiceDetailScreen> createState() =>
      _PurchaseInvoiceDetailScreenState();
}

class _PurchaseInvoiceDetailScreenState
    extends State<PurchaseInvoiceDetailScreen> {
  final PurchaseInvoiceService _purchaseInvoiceService =
      PurchaseInvoiceService();
  late List<dynamic> purchaseInvoiceData = [];

  Future<void> _getDataView() async {
    await _purchaseInvoiceService.getDataView(widget.purchaseInvoiceId);

    setState(() {
      purchaseInvoiceData = _purchaseInvoiceService.dataView;
    });
  }

  @override
  void initState() {
    super.initState();
    _getDataView();
  }

  @override
  Widget build(BuildContext context) {
    final List<dynamic> data = purchaseInvoiceData;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Faktur Pembelian'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Informasi'),
              Tab(text: 'Daftar Barang'),
              Tab(text: 'Pembayaran'),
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
                  TabPayment(data: data)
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

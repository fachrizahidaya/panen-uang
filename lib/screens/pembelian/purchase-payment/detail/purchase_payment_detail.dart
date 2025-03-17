import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/helpers/helper.dart';
import 'package:panen_uang_app/models/pembelian/purchase_payment.dart';
import 'package:panen_uang_app/screens/pembelian/purchase-payment/detail/tab_information.dart';
import 'package:panen_uang_app/screens/pembelian/purchase-payment/detail/tab_item_list.dart';

class PurchasePaymentDetailScreen extends StatefulWidget {
  final String purchasePaymentId;

  const PurchasePaymentDetailScreen(
      {super.key, required this.purchasePaymentId});

  @override
  State<PurchasePaymentDetailScreen> createState() =>
      _PurchasePaymentDetailScreenState();
}

class _PurchasePaymentDetailScreenState
    extends State<PurchasePaymentDetailScreen> {
  final PurchasePaymentService _purchasePaymentService =
      PurchasePaymentService();
  late List<dynamic> purchasePaymentData = [];

  Future<void> _getDataView() async {
    await _purchasePaymentService.getDataView(widget.purchasePaymentId);

    setState(() {
      purchasePaymentData = _purchasePaymentService.dataView;
    });
  }

  @override
  void initState() {
    super.initState();
    _getDataView();
  }

  @override
  Widget build(BuildContext context) {
    final List<dynamic> data = purchasePaymentData;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Pembayaran Pembelian'),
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
                              'Jumlah Pembayaran',
                              style: TextStyle(
                                fontSize: CustomTheme().fontSize('lg'),
                                fontWeight:
                                    CustomTheme().fontWeight('semibold'),
                              ),
                            ),
                            Text(
                              Helper()
                                  .currencyFormat(data[0]['jumlah_pembayaran']),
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
                              'Faktur Dibayar',
                              style: TextStyle(
                                fontSize: CustomTheme().fontSize('lg'),
                                fontWeight:
                                    CustomTheme().fontWeight('semibold'),
                              ),
                            ),
                            Text(
                              Helper()
                                  .currencyFormat(data[0]['faktur_dibayar']),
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

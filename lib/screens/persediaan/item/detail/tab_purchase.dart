import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/dataview/view_text.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/helpers/helper.dart';

class TabPurchase extends StatefulWidget {
  // ignore: prefer_typing_uninitialized_variables
  final data;

  const TabPurchase({super.key, this.data});

  @override
  State<TabPurchase> createState() => _TabPurchaseState();
}

class _TabPurchaseState extends State<TabPurchase> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Card(
        child: Container(
          padding: const EdgeInsets.all(12),
          child: data.isNotEmpty
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                      ViewText(
                        viewLabel: 'Satuan Beli',
                        viewValue: data[0]['satuan_beli']['nama'].toString(),
                      ),
                      CustomTheme().vGap('xl'),
                      ViewText(
                        viewLabel: 'Harga Beli',
                        viewValue: Helper().numberFormat(data[0]['harga_beli']),
                      ),
                      CustomTheme().vGap('xl'),
                      ViewText(
                        viewLabel: 'Min. Stok',
                        viewValue: '${data[0]['min_stok']}',
                      ),
                    ])
              : Container(),
        ),
      ),
    );
  }
}

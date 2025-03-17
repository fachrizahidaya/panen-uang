import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/dataview/view_text.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/helpers/helper.dart';

class TabSupplySales extends StatefulWidget {
  // ignore: prefer_typing_uninitialized_variables
  final data;

  const TabSupplySales({super.key, this.data});

  @override
  State<TabSupplySales> createState() => _TabSupplySalesState();
}

class _TabSupplySalesState extends State<TabSupplySales> {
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
                        viewLabel: 'Satuan',
                        viewValue: data[0]['satuan_barang'][0]['satuan']
                            ['nama'],
                      ),
                      CustomTheme().vGap('xl'),
                      ViewText(
                        viewLabel: 'Harga Setoran',
                        viewValue: Helper().numberFormat(
                            data[0]['satuan_barang'][0]['harga_satuan']),
                      ),
                      CustomTheme().vGap('xl'),
                      ViewText(
                        viewLabel: 'Konversi',
                        viewValue: '${data[0]['satuan_barang'][0]['konversi']}',
                      ),
                    ])
              : Container(),
        ),
      ),
    );
  }
}

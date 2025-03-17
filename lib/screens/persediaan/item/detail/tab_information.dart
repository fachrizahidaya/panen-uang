import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/dataview/view_text.dart';
import 'package:panen_uang_app/components/theme.dart';

class TabInformation extends StatefulWidget {
  // ignore: prefer_typing_uninitialized_variables
  final data;

  const TabInformation({super.key, this.data});

  @override
  State<TabInformation> createState() => _TabInformationState();
}

class _TabInformationState extends State<TabInformation> {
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
                        viewLabel: 'Nama',
                        viewValue: data[0]['nama'].toString(),
                      ),
                      CustomTheme().vGap('xl'),
                      ViewText(
                        viewLabel: 'Kategori',
                        viewValue:
                            data[0]['kategori_barang']['nama'].toString(),
                      ),
                      // CustomTheme().vGap('xl'),
                      // ViewText(
                      //   viewLabel: 'Tanggal Pesanan',
                      //   viewValue: Helper().dateConvert(
                      //     DateTime.parse(data[0]['tanggal']),
                      //   ),
                      // ),

                      CustomTheme().vGap('xl'),
                      ViewText(
                        viewLabel: 'SKU',
                        viewValue: '${data[0]['sku']}',
                      ),
                      CustomTheme().vGap('xl'),
                      ViewText(
                        viewLabel: 'Barcode',
                        viewValue: '${data[0]['barcode']}',
                      ),
                    ])
              : Container(),
        ),
      ),
    );
  }
}

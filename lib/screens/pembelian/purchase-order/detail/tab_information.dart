import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/dataview/view_text.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/helpers/helper.dart';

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

    return Container(
        color: const Color(0xFFEBEBEB),
        child: SingleChildScrollView(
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
                            viewLabel: 'No. Pesanan',
                            viewValue: data[0]['nomor'].toString(),
                          ),
                          CustomTheme().vGap('xl'),
                          ViewText(
                            viewLabel: 'Pemasok',
                            viewValue: data[0]['pemasok']['nama'].toString(),
                          ),
                          CustomTheme().vGap('xl'),
                          ViewText(
                            viewLabel: 'Tanggal Pesanan',
                            viewValue: Helper().dateConvert(
                              DateTime.parse(data[0]['tanggal']),
                            ),
                          ),
                          CustomTheme().vGap('xl'),
                          ViewText(
                            viewLabel: 'Jatuh Tempo',
                            viewValue: Helper().dateConvert(
                              DateTime.parse(data[0]['jatuh_tempo']),
                            ),
                          ),
                          CustomTheme().vGap('xl'),
                          ViewText(
                            viewLabel: 'Alamat Pengiriman',
                            viewValue: data[0]['alamat_pengiriman'] ?? '-',
                          ),
                          CustomTheme().vGap('xl'),
                          ViewText(
                            viewLabel: 'Catatan',
                            viewValue: data[0]['notes'] != null
                                ? data[0]['notes'].toString()
                                : '-',
                          ),
                        ])
                  : Container(),
            ),
          ),
        ));
  }
}

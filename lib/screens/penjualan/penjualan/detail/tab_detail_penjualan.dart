import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/badge.dart';
import 'package:panen_uang_app/components/dataview/view_text.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/helpers/helper.dart';

class TabDetailPenjualan extends StatefulWidget {
  // ignore: prefer_typing_uninitialized_variables
  final data;
  const TabDetailPenjualan({
    super.key,
    this.data,
  });

  @override
  State<TabDetailPenjualan> createState() => _TabDetailPenjualanState();
}

class _TabDetailPenjualanState extends State<TabDetailPenjualan> {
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
                      CustomBadge(
                        label: data[0]['status'].toString(),
                        size: 'md',
                        bgColor: CustomTheme().statusColor(
                          data[0]['status'].toString(),
                        ),
                        textColor: CustomTheme().statusTextColor(
                          data[0]['status'].toString(),
                        ),
                      ),
                      CustomTheme().vGap('xl'),
                      ViewText(
                        viewLabel: 'Nomor',
                        viewValue: data[0]['nomor'].toString(),
                      ),
                      CustomTheme().vGap('xl'),
                      ViewText(
                        viewLabel: 'Tgl. Penjualan',
                        viewValue: Helper().dateConvert(
                          DateTime.parse(data[0]['tanggal']),
                        ),
                      ),
                      CustomTheme().vGap('xl'),
                      ViewText(
                        viewLabel: 'Pasgat',
                        viewValue:
                            '${data[0]['pasgat']['outlet']} - ${data[0]['pasgat']['nama']}',
                      ),
                      CustomTheme().vGap('xl'),
                      ViewText(
                        viewLabel: 'Kopasgat',
                        viewValue: data[0]['kopasgat']['nama'] ?? '-',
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
    );
  }
}

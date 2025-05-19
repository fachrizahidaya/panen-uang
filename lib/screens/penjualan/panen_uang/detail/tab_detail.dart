import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/badge.dart';
import 'package:panen_uang_app/components/dataview/view_text.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/helpers/helper.dart';

class TabDetail extends StatefulWidget {
  // ignore: prefer_typing_uninitialized_variables
  final data;
  const TabDetail({
    super.key,
    this.data,
  });

  @override
  State<TabDetail> createState() => _TabDetailState();
}

class _TabDetailState extends State<TabDetail> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final List<dynamic> data = widget.data;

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
                            viewLabel: 'Tipe Panen Uang',
                            viewValue: data[0]['tipe_panen'].toString(),
                          ),
                          CustomTheme().vGap('xl'),
                          ViewText(
                            viewLabel: 'Tgl. Hitung Panen Uang',
                            viewValue: data[0]['tanggal_proses'] == null
                                ? "-"
                                : Helper().dateConvert(
                                    DateTime.parse(data[0]['tanggal_proses']),
                                  ),
                          ),
                          CustomTheme().vGap('xl'),
                          ViewText(
                            viewLabel: 'Periode Tutup Buku',
                            viewValue: "${Helper().dateConvert(
                              DateTime.parse(data[0]['mulai_tanggal']),
                            )} - ${Helper().dateConvert(
                              DateTime.parse(data[0]['sampai_tanggal']),
                            )}",
                          ),
                        ])
                  : Container(),
            ),
          ),
        ));
  }
}

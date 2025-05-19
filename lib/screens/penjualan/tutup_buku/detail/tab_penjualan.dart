import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/badge.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/helpers/helper.dart';

class TabPenjualan extends StatefulWidget {
  // ignore: prefer_typing_uninitialized_variables
  final data;
  const TabPenjualan({
    super.key,
    this.data,
  });

  @override
  State<TabPenjualan> createState() => _TabPenjualanState();
}

class _TabPenjualanState extends State<TabPenjualan> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final List<dynamic> data = widget.data[0]['tutup_buku_penjualan'];

    return Container(
        color: const Color(0xFFEBEBEB),
        child: data.isNotEmpty
            ? ListView.separated(
                scrollDirection: Axis.vertical,
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: data.length,
                shrinkWrap: true,
                padding: const EdgeInsets.all(16),
                itemBuilder: (context, index) {
                  return Card(
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                data[index]['penjualan']['nomor'].toString(),
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              data[index]['penjualan']['panen_awal'] == 1
                                  ? CustomBadge(
                                      label: 'Panen Awal',
                                      size: 'xs',
                                      bgColor: Colors.grey.shade500,
                                      textColor: Colors.white,
                                    )
                                  : Container(),
                            ],
                          ),
                          Text(
                            Helper().dateConvert(
                              DateTime.parse(
                                  data[index]['penjualan']['tanggal']),
                            ),
                          ),
                          CustomTheme().vGap('md'),
                          Text(
                            '${data[0]['pasgat']['outlet']} - ${data[0]['pasgat']['nama']}',
                          ),
                          CustomTheme().vGap('md'),
                          Container(
                            alignment: Alignment.centerRight,
                            child: Text(
                              Helper().currencyFormat(
                                  data[index]['total_penjualan']),
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
                separatorBuilder: (BuildContext context, int index) {
                  return CustomTheme().vGap('xl');
                },
              )
            : const Center(child: Text('No Data')));
  }
}

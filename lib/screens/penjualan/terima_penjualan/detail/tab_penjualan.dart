import 'package:flutter/material.dart';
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
    final List<dynamic> data = widget.data[0]['terima_penjualan_detail'];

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
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                data[index]['penjualan']['nomor'].toString(),
                                style: TextStyle(
                                  fontSize: CustomTheme().fontSize('lg'),
                                  fontWeight:
                                      CustomTheme().fontWeight('semibold'),
                                ),
                              ),
                              Text(
                                Helper().dateConvert(
                                  DateTime.parse(
                                      data[index]['penjualan']['tanggal']),
                                ),
                                style: TextStyle(
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                          CustomTheme().vGap('lg'),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Jumlah Bayar',
                              ),
                              Text(
                                Helper().numberFormat(
                                    data[index]['jumlah_pembayaran']),
                              ),
                            ],
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Diskon',
                              ),
                              Text(
                                Helper().numberFormat(data[index]['diskon']),
                              ),
                            ],
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Total',
                              ),
                              Text(
                                Helper().numberFormat(
                                    data[index]['total_pembayaran']),
                              ),
                            ],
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

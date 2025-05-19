import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/badge.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/helpers/helper.dart';

class TabItemList extends StatefulWidget {
  // ignore: prefer_typing_uninitialized_variables
  final data;

  const TabItemList({super.key, this.data});

  @override
  State<TabItemList> createState() => _TabItemListState();
}

class _TabItemListState extends State<TabItemList> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final List<dynamic> data =
        widget.data[0]['permintaan_barang_kopasgat_detail'];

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
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(
                                  data[index]['barang']['nama'].toString(),
                                  style: TextStyle(
                                    fontSize: CustomTheme().fontSize('lg'),
                                    fontWeight:
                                        CustomTheme().fontWeight('semibold'),
                                  ),
                                ),
                              ),
                              CustomTheme().hGap('md'),
                              CustomBadge(
                                label: data[index]['status'].toString(),
                                size: 'xs',
                                bgColor: CustomTheme().statusColor(
                                  data[index]['status'].toString(),
                                ),
                                textColor: CustomTheme().statusTextColor(
                                  data[index]['status'].toString(),
                                ),
                              ),
                            ],
                          ),
                          CustomTheme().vGap('md'),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Qty Pesanan',
                              ),
                              Text(
                                '${Helper().numberFormat(data[index]['qty'])} ${data[index]['satuan']['nama']}',
                              ),
                            ],
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Qty Terproses',
                              ),
                              Text(
                                '${Helper().numberFormat(data[index]['qty_proses'])} ${data[index]['satuan']['nama']}',
                              ),
                            ],
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Qty Sisa',
                              ),
                              Text(
                                '${Helper().numberFormat(data[index]['qty'] - data[index]['qty_proses'])} ${data[index]['satuan']['nama']}',
                              ),
                            ],
                          ),

                          // Text(
                          //   data[index]['barang']['nama'].toString(),
                          //   style: TextStyle(
                          //     fontSize: CustomTheme().fontSize('lg'),
                          //     fontWeight: CustomTheme().fontWeight('semibold'),
                          //   ),
                          // ),
                          // CustomTheme().vGap('md'),

                          // Row(
                          //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          //   crossAxisAlignment: CrossAxisAlignment.start,
                          //   children: [
                          //     Text(
                          //       "${data[index]['satuan']['nama']}",
                          //     ),
                          //     Text(
                          //       "${data[index]['qty']}",
                          //     ),
                          //     Text(
                          //       "${data[index]['qty_proses']}",
                          //     ),
                          //     Text(
                          //       (data[index]['status']),
                          //       style: TextStyle(
                          //         fontWeight: CustomTheme().fontWeight('semibold'),
                          //       ),
                          //     ),
                          //   ],
                          // ),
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

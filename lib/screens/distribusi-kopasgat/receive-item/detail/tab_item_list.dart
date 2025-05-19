import 'package:flutter/material.dart';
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
    final List<dynamic> data = widget.data[0]['terima_barang_kopasgat_detail'];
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
                          Text(
                            data[index]['barang']['nama'].toString(),
                            style: TextStyle(
                              fontSize: CustomTheme().fontSize('lg'),
                              fontWeight: CustomTheme().fontWeight('semibold'),
                            ),
                          ),
                          Text(
                            'Pengiriman ${data[index]['pengiriman_barang_kopasgat']['nomor']}',
                          ),
                          Text(
                            data[index]['gudang']['nama'],
                          ),
                          CustomTheme().vGap('md'),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Qty Kirim',
                              ),
                              Text(
                                '${Helper().numberFormat(data[index]['qty_kirim'])} ${data[index]['satuan']['nama']}',
                              ),
                            ],
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Qty Terima',
                              ),
                              Text(
                                '${Helper().numberFormat(data[index]['qty_terima'])} ${data[index]['satuan']['nama']}',
                              ),
                            ],
                          ),
                          // Row(
                          //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          //   crossAxisAlignment: CrossAxisAlignment.start,
                          //   children: [
                          //     // Text(
                          //     //   "${data[index]['pengiriman_barang_kopasgat']['nomor']}",
                          //     // ),
                          //     Text(
                          //       "${data[index]['satuan']['nama']}",
                          //     ),
                          //     Text(
                          //       "${data[index]['qty_kirim']}",
                          //     ),
                          //     Text(
                          //       "${data[index]['qty_terima']}",
                          //     ),
                          //     Text(
                          //       (data[index]['gudang']['nama']),
                          //       style: TextStyle(
                          //         fontWeight: CustomTheme().fontWeight('semibold'),
                          //       ),
                          //     ),
                          //   ],
                          // ),
                          CustomTheme().vGap('md'),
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

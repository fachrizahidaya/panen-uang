import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/card/custom_card.dart';
import 'package:panen_uang_app/components/theme.dart';

class TabHistory extends StatefulWidget {
  // ignore: prefer_typing_uninitialized_variables
  final data;

  const TabHistory({super.key, this.data});

  @override
  State<TabHistory> createState() => _TabHistoryState();
}

class _TabHistoryState extends State<TabHistory> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final List<dynamic> data = widget.data[0]['terima'];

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
                  return CustomCard(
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
                                "${data[index]['terima_pemindahan_barang']['nomor']}",
                              ),
                              Text(
                                "${data[index]['terima_pemindahan_barang']['tanggal']}",
                              ),
                              Text(
                                "${data[index]['terima_pemindahan_barang']['catatan']}",
                              ),
                            ],
                          ),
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

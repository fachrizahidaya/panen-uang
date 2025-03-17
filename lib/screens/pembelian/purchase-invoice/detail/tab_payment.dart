import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/helpers/helper.dart';

class TabPayment extends StatefulWidget {
  // ignore: prefer_typing_uninitialized_variables
  final data;

  const TabPayment({super.key, this.data});

  @override
  State<TabPayment> createState() => _TabPaymentState();
}

class _TabPaymentState extends State<TabPayment> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final List<dynamic> data = widget.data[0]['pembayaran_pembelian_faktur'];

    return data.isNotEmpty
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
                        "${data[index]['pembayaran_pembelian']['nomor']}",
                      ),
                      Text(
                        Helper().dateConvert(
                          DateTime.parse(
                              data[index]['pembayaran_pembelian']['tanggal']),
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Text(
                          //   Helper().dateConvert(
                          //     DateTime.parse(data[index]['faktur_pembelian']
                          //         ['jatuh_tempo']),
                          //   ),
                          // ),
                          Text(
                            Helper().currencyFormat(
                                data[index]['jumlah_pembayaran']),
                            style: TextStyle(
                              fontSize: CustomTheme().fontSize('lg'),
                              fontWeight: CustomTheme().fontWeight('semibold'),
                            ),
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
        : const Center(child: Text('No Data'));
  }
}

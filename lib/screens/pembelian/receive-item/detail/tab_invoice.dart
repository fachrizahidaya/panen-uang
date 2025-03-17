import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/helpers/helper.dart';

class TabInvoice extends StatefulWidget {
  // ignore: prefer_typing_uninitialized_variables
  final data;

  const TabInvoice({super.key, this.data});

  @override
  State<TabInvoice> createState() => _TabInvoiceState();
}

class _TabInvoiceState extends State<TabInvoice> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final List<dynamic> data = widget.data[0]['faktur_pembelian_barang'];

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
                        "${data[index]['referensi_no']}",
                      ),
                      Text(
                        'Tanggal Faktur: ${Helper().dateConvert(
                          DateTime.parse(
                              data[index]['faktur_pembelian']['tanggal']),
                        )}',
                      ),
                      Text(
                        'Jatuh Tempo: ${Helper().dateConvert(
                          DateTime.parse(
                              data[index]['faktur_pembelian']['jatuh_tempo']),
                        )}',
                      ),
                      Text(
                        Helper().currencyFormat(
                            data[index]['faktur_pembelian']['total']),
                        style: TextStyle(
                          fontSize: CustomTheme().fontSize('lg'),
                          fontWeight: CustomTheme().fontWeight('semibold'),
                        ),
                      ),
                      Text(
                        "${data[index]['faktur_pembelian']['status']}",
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
        : const Center(child: Text('No Data'));
  }
}

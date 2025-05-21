import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/helpers/helper.dart';

class TabFormPenjualan extends StatefulWidget {
  // ignore: prefer_typing_uninitialized_variables
  final formData;
  final List<dynamic> arrPenjualan;
  const TabFormPenjualan({
    super.key,
    required this.arrPenjualan,
    this.formData,
  });

  @override
  State<TabFormPenjualan> createState() => _TabFormPenjualanState();
}

class _TabFormPenjualanState extends State<TabFormPenjualan> {
  late List<dynamic> data = [];

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final List<dynamic> data = widget.arrPenjualan;

    return Scaffold(
      backgroundColor: const Color(0xFFEBEBEB),
      body: data.isNotEmpty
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
                              data[index]['nomor'].toString(),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              Helper().dateConvert(
                                DateTime.parse(
                                  data[index]['tanggal'].toString(),
                                ),
                              ),
                            ),
                          ],
                        ),
                        Text(
                          '${data[index]['pasgat']['outlet']} - ${data[index]['pasgat']['nama']}',
                        ),
                        Container(
                          alignment: Alignment.topRight,
                          child: Text(
                            Helper()
                                .currencyFormat(data[index]['total_penjualan']),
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
          : const Center(
              child: Text('No data'),
            ),
    );
  }
}

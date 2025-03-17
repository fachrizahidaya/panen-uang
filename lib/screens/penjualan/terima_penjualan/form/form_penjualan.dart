import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/badge.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/helpers/helper.dart';
import 'package:panen_uang_app/models/penjualan/penjualan.dart';
import 'package:provider/provider.dart';

class FormPenjualan extends StatefulWidget {
  final String pasgatId;
  final List<dynamic> arrPenjualan;
  const FormPenjualan(
      {super.key, required this.pasgatId, required this.arrPenjualan});

  @override
  State<FormPenjualan> createState() => _FormPenjualanState();
}

class _FormPenjualanState extends State<FormPenjualan> {
  final GlobalKey<FormState> _formPenjualanKey = GlobalKey();

  late List<dynamic> barangOption = [];
  late List<dynamic> dataViewPenjualan = [];
  late List<dynamic> satuanPenjualanOption = [];
  late List<dynamic> gudangOption = [];
  late int stokTersedia = 0;
  // late List<dynamic> arrPenjualan = [];
  late List<dynamic> listPenjualanPending = [];

  Future<void> _getPenjualanPending() async {
    try {
      await Provider.of<PenjualanService>(context, listen: false)
          .getDataPending({
        'pasgat_id': widget.pasgatId.toString(),
      });

      final List<dynamic> array =
          // ignore: use_build_context_synchronously
          Provider.of<PenjualanService>(context, listen: false).dataListPending;

      setState(() {
        for (var item in array) {
          if (widget.arrPenjualan.isNotEmpty) {
            var exist = widget.arrPenjualan.firstWhere(
              (open) => open['penjualan_id'] == item['id'],
            );

            if (exist == null) {
              listPenjualanPending.add({
                'penjualan_id': item['id'],
                'nomor': item['nomor'],
                'tanggal': item['tanggal'],
                'jumlah_terutang': item['total'],
                'jumlah_pembayaran': item['total'],
                'diskon': 0,
                'total_pembayaran': item['total'],
                'is_checked': false
              });
            }
          } else {
            listPenjualanPending.add({
              'penjualan_id': item['id'],
              'nomor': item['nomor'],
              'tanggal': item['tanggal'],
              'jumlah_terutang': item['total'],
              'jumlah_pembayaran': item['total'],
              'diskon': 0,
              'total_pembayaran': item['total'],
              'is_checked': false
            });
          }
        }
      });
    } catch (e) {
      throw Exception("Error fetching barang option: $e");
    }
  }

  @override
  void initState() {
    super.initState();
    _getPenjualanPending();
  }

  Future<void> _submit() async {
    if (_formPenjualanKey.currentState!.validate()) {
      _formPenjualanKey.currentState?.save();

      var selectedPenjualan = listPenjualanPending.firstWhere(
        (item) => item['is_checked'] == true,
      );

      Navigator.pop(context, selectedPenjualan);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: CustomTheme().containerBottomSheetDecoration(),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomTheme().horizontalLineBottomSheet(),
          Padding(
            padding: const EdgeInsets.only(
              left: 16.0,
              right: 16,
              bottom: 16,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Penjualan',
                    style: TextStyle(
                      fontSize: CustomTheme().fontSize('xl'),
                      fontWeight: CustomTheme().fontWeight('bold'),
                    ),
                  ),
                ),
                listPenjualanPending.isNotEmpty
                    ? GestureDetector(
                        onTap: _submit,
                        child: Text(
                          'Tambah',
                          style: TextStyle(
                            color: CustomTheme().colors('base'),
                            fontSize: CustomTheme().fontSize('md'),
                            fontWeight: CustomTheme().fontWeight('bold'),
                          ),
                        ),
                      )
                    : Container(),
              ],
            ),
          ),
          Flexible(
            fit: FlexFit.loose,
            child: Scrollbar(
              thickness: 4,
              child: Form(
                key: _formPenjualanKey,
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: listPenjualanPending.length,
                  itemBuilder: (context, index) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                          vertical: 8, horizontal: 16.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    Text(
                                      listPenjualanPending[index]['nomor']
                                          .toString(),
                                      style: TextStyle(
                                        fontSize: CustomTheme().fontSize('lg'),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      Helper().dateConvert(
                                        DateTime.parse(
                                          listPenjualanPending[index]['tanggal']
                                              .toString(),
                                        ),
                                      ),
                                      style: TextStyle(
                                        fontSize: CustomTheme().fontSize('xs'),
                                      ),
                                    ),
                                  ],
                                ),
                                Container(
                                  alignment: Alignment.topRight,
                                  child: Text(
                                    Helper().currencyFormat(
                                        listPenjualanPending[index]
                                            ['total_pembayaran']),
                                    style: TextStyle(
                                      fontSize: CustomTheme().fontSize('lg'),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Checkbox(
                            value: listPenjualanPending[index]['is_checked'] ??
                                false,
                            onChanged: (value) {
                              setState(() {
                                listPenjualanPending[index]['is_checked'] =
                                    value;
                              });
                            },
                          ),
                        ],
                      ),
                    );
                  },
                  separatorBuilder: (BuildContext context, int index) {
                    return const Divider(
                      height: 0,
                      thickness: 0.5,
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

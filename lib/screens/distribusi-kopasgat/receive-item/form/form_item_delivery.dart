import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/models/distribusi-kopasgat/kopasgat_distribution_provider.dart';
import 'package:provider/provider.dart';

class FormItemDelivery extends StatefulWidget {
  final String pengirimanId;
  final List<dynamic> arrPengiriman;
  final void Function(String)? onHandleChangeInput;

  const FormItemDelivery(
      {super.key,
      required this.pengirimanId,
      required this.arrPengiriman,
      this.onHandleChangeInput});

  @override
  State<FormItemDelivery> createState() => _FormItemDeliveryState();
}

class _FormItemDeliveryState extends State<FormItemDelivery> {
  final GlobalKey<FormState> _formPenjualanKey = GlobalKey();

  late List<dynamic> listPengirimanPending = [];
  late String nomorPengiriman = '';

  Future<void> _getPengirimanPending() async {
    try {
      await Provider.of<KopasgatDistributionProvider>(context, listen: false)
          .getDataListOption(
              '/pengiriman-barang-kopasgat/${widget.pengirimanId}/barang/pending',
              {});
      final result =
          // ignore: use_build_context_synchronously
          Provider.of<KopasgatDistributionProvider>(context, listen: false)
              .dataListOption;

      if (result.isNotEmpty) {
        setState(() {
          nomorPengiriman = result[0][0]['pengiriman_barang_kopasgat']['nomor'];

          for (var item in result[0]) {
            if (widget.arrPengiriman.isNotEmpty) {
              // var exist = widget.arrPengiriman.where(
              //   (open) =>
              //       open['pengiriman_barang_kopasgat_detail_id'] == item['id'],
              // );

              bool exists = widget.arrPengiriman
                  .any((open) => open['referensi_detail_id'] == item['id']);

              if (!exists) {
                listPengirimanPending.add({
                  'pengiriman_barang_kopasgat_id':
                      item['pengiriman_barang_kopasgat_id'],
                  'pengiriman_barang_kopasgat_detail_id': item['id'],
                  'barang_id': item['barang_id'],
                  'no_pengiriman': item['pengiriman_barang_kopasgat']['nomor'],
                  'sku': item['barang'].sku,
                  'nama_barang': item['barang']['nama'],
                  'satuan_id': item['satuan_id'],
                  'nama_satuan': item['satuan']['nama'],
                  'qty_kirim': item['qty_kirim'] - item['qty_terima'],
                  'qty_terima': item['qty_kirim'] - item['qty_terima'],
                  'gudang_id': item['gudang_tujuan_id'],
                  'nama_gudang': item['gudang_tujuan']['nama'],
                  'is_checked': false
                });
              }
            } else {
              listPengirimanPending.add({
                'pengiriman_barang_kopasgat_id':
                    item['pengiriman_barang_kopasgat_id'],
                'pengiriman_barang_kopasgat_detail_id': item['id'],
                'barang_id': item['barang_id'],
                'no_pengiriman': item['pengiriman_barang_kopasgat']['nomor'],
                'sku': item['barang']['sku'],
                'nama_barang': item['barang']['nama'],
                'satuan_id': item['satuan_id'],
                'nama_satuan': item['satuan']['nama'],
                'qty_kirim': item['qty_kirim'] - item['qty_terima'],
                'qty_terima': item['qty_kirim'] - item['qty_terima'],
                'gudang_id': item['gudang_tujuan_id'],
                'nama_gudang': item['gudang_tujuan']['nama'],
                'is_checked': false
              });
            }
          }
        });
      }
    } catch (e) {
      throw Exception("Error fetching barang option: $e");
    }
  }

  @override
  void initState() {
    super.initState();
    _getPengirimanPending();
  }

  Future<void> _submit() async {
    if (_formPenjualanKey.currentState!.validate()) {
      _formPenjualanKey.currentState?.save();

      List<dynamic> selectedPenjualan = [];
      for (var item in listPengirimanPending) {
        if (item['is_checked'] == true) {
          selectedPenjualan.add(item);
        }
      }
      if (widget.onHandleChangeInput != null) {
        widget.onHandleChangeInput!(widget.pengirimanId);
      }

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
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pengiriman',
                        style: TextStyle(
                          fontSize: CustomTheme().fontSize('xl'),
                          fontWeight: CustomTheme().fontWeight('bold'),
                        ),
                      ),
                      Text(
                        'No. Pengiriman: $nomorPengiriman',
                        style:
                            TextStyle(fontSize: CustomTheme().fontSize('sm')),
                      ),
                    ],
                  ),
                ),
                listPengirimanPending.isNotEmpty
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
                  child: ListView(
                    shrinkWrap: true,
                    children: (listPengirimanPending)
                        .where((item) => item != null && item is Map)
                        .fold<Map<String, List<Map<String, dynamic>>>>({},
                            (map, item) {
                          final key =
                              item['referensi_id']?.toString() ?? 'unknown';
                          map[key] = [...(map[key] ?? []), item];
                          return map;
                        })
                        .entries
                        .map((entry) {
                          final groupItems = entry.value;
                          final isGroupChecked = groupItems
                              .every((item) => item['is_checked'] == true);

                          return Column(
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16.0, vertical: 8),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          // Text(
                                          //   groupItems.first['no_referensi'],
                                          //   style: TextStyle(
                                          //     fontSize:
                                          //         CustomTheme().fontSize('lg'),
                                          //     fontWeight: FontWeight.w600,
                                          //   ),
                                          // ),
                                          ...groupItems.map((item) {
                                            final namaBarang =
                                                item['nama_barang'] ?? '-';
                                            final qty = item['qty_kirim'] ?? 0;
                                            final satuan =
                                                item['nama_satuan'] ?? '';
                                            return Text(
                                              "$namaBarang - $qty $satuan",
                                              style: TextStyle(
                                                fontSize: CustomTheme()
                                                    .fontSize('sm'),
                                              ),
                                            );
                                            // ignore: unnecessary_to_list_in_spreads
                                          }).toList(),
                                        ],
                                      ),
                                    ),
                                    Checkbox(
                                      value: isGroupChecked,
                                      onChanged: (value) {
                                        setState(() {
                                          for (var item in groupItems) {
                                            item['is_checked'] = value ?? false;
                                          }
                                        });
                                      },
                                    ),
                                  ],
                                ),
                              ),
                              const Divider(height: 0, thickness: 0.5),
                            ],
                          );
                        })
                        .toList(),
                  )

                  //     ListView.separated(
                  //   shrinkWrap: true,
                  //   itemCount: listPengirimanPending.length,
                  //   itemBuilder: (context, index) {
                  //     return Container(
                  //       padding: const EdgeInsets.symmetric(
                  //           vertical: 8, horizontal: 16.0),
                  //       child: Row(
                  //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  //         crossAxisAlignment: CrossAxisAlignment.center,
                  //         children: [
                  //           Expanded(
                  //             child: Row(
                  //               mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  //               crossAxisAlignment: CrossAxisAlignment.start,
                  //               children: [
                  //                 Column(
                  //                   crossAxisAlignment: CrossAxisAlignment.start,
                  //                   mainAxisAlignment: MainAxisAlignment.start,
                  //                   children: [
                  //                     Text(
                  //                       listPengirimanPending[index]
                  //                               ['nama_barang']
                  //                           .toString(),
                  //                       style: TextStyle(
                  //                         fontSize: CustomTheme().fontSize('lg'),
                  //                         fontWeight: FontWeight.w600,
                  //                       ),
                  //                     ),
                  //                     Text(
                  //                       '${listPengirimanPending[index]['qty_kirim'].toString()} ${listPengirimanPending[index]['nama_satuan']}',
                  //                       style: TextStyle(
                  //                         fontSize: CustomTheme().fontSize('sm'),
                  //                       ),
                  //                     ),
                  //                     Text(
                  //                       listPengirimanPending[index]
                  //                           ['nama_gudang'],
                  //                       style: TextStyle(
                  //                         fontSize: CustomTheme().fontSize('sm'),
                  //                       ),
                  //                     ),
                  //                   ],
                  //                 ),
                  //               ],
                  //             ),
                  //           ),
                  //           Checkbox(
                  //             value: listPengirimanPending[index]['is_checked'] ??
                  //                 false,
                  //             onChanged: (value) {
                  //               setState(() {
                  //                 listPengirimanPending[index]['is_checked'] =
                  //                     value;
                  //               });
                  //             },
                  //           ),
                  //         ],
                  //       ),
                  //     );
                  //   },
                  //   separatorBuilder: (BuildContext context, int index) {
                  //     return const Divider(
                  //       height: 0,
                  //       thickness: 0.5,
                  //     );
                  //   },
                  // ),
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

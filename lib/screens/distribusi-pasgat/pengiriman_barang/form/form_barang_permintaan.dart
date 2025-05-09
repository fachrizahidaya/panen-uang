import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/models/distribusi-pasgat/distribusi_pasgat_provider.dart';
import 'package:provider/provider.dart';

class FormBarangPermintaan extends StatefulWidget {
  final String permintaanId;
  final List<dynamic> arrPermintaan;
  final void Function(String)? onHandleChangeInput;

  const FormBarangPermintaan(
      {super.key,
      required this.permintaanId,
      required this.arrPermintaan,
      this.onHandleChangeInput});

  @override
  State<FormBarangPermintaan> createState() => _FormBarangPermintaanState();
}

class _FormBarangPermintaanState extends State<FormBarangPermintaan> {
  final GlobalKey<FormState> _formPenjualanKey = GlobalKey();

  late List<dynamic> barangOption = [];
  late List<dynamic> dataViewPenjualan = [];
  late List<dynamic> satuanPenjualanOption = [];
  late List<dynamic> gudangOption = [];
  late int stokTersedia = 0;
  late List<dynamic> listPermintaanPending = [];

  Future<void> _getPermintaanPending() async {
    try {
      await Provider.of<DistribusiPasgatProvider>(context, listen: false)
          .getDataListOption(
              '/permintaan-barang-pasgat/${widget.permintaanId}/barang/pending',
              {});
      final result =
          // ignore: use_build_context_synchronously
          Provider.of<DistribusiPasgatProvider>(context, listen: false)
              .dataListOption;

      setState(() {
        for (var item in result[0]) {
          if (widget.arrPermintaan.isNotEmpty) {
            // var exist = widget.arrPermintaan.firstWhere(
            //   (open) => open['referensi_detail_id'] == item['id'],
            // );

            bool exists = widget.arrPermintaan
                .any((open) => open['referensi_detail_id'] == item['id']);

            if (!exists) {
              listPermintaanPending.add({
                'nama_referensi': "Permintaan Barang",
                'no_referensi': item['permintaan_barang_pasgat']['nomor'],
                'referensi_id': item['permintaan_barang_pasgat']['id'],
                'referensi_detail_id': item['id'],
                'barang_id': item['barang_id'],
                'no_pesanan': item['permintaan_barang_pasgat']['nomor'],
                'alamat_pengiriman': item['permintaan_barang_pasgat']
                    ['alamat_pengiriman'],
                'sku': item['barang']['sku'],
                'nama_barang': item['barang']['nama'],
                'satuan_id': item['satuan_id'],
                'nama_satuan': item['satuan']['nama'],
                'qty_permintaan': item['qty'] - item['qty_proses'],
                'qty_kirim': item['qty'] - item['qty_proses'],
                'gudang_sumber_id': null,
                'gudang_tujuan_id': item['gudang_id'],
                'nama_gudang_tujuan': item['gudang']['nama'],
                'satuan_barang': item['barang']['satuan_barang'],
                'is_checked': false
              });
            }
          } else {
            listPermintaanPending.add({
              'nama_referensi': "Permintaan Barang",
              'no_referensi': item['permintaan_barang_pasgat']['nomor'],
              'referensi_id': item['permintaan_barang_pasgat']['id'],
              'referensi_detail_id': item['id'],
              'barang_id': item['barang_id'],
              'no_pesanan': item['permintaan_barang_pasgat']['nomor'],
              'alamat_pengiriman': item['permintaan_barang_pasgat']
                  ['alamat_pengiriman'],
              'sku': item['barang']['sku'],
              'nama_barang': item['barang']['nama'],
              'satuan_id': item['satuan_id'],
              'nama_satuan': item['satuan']['nama'],
              'qty_permintaan': item['qty'] - item['qty_proses'],
              'qty_kirim': item['qty'] - item['qty_proses'],
              'gudang_sumber_id': null,
              'gudang_tujuan_id': item['gudang_id'],
              'nama_gudang_tujuan': item['gudang']['nama'],
              'satuan_barang': item['barang']['satuan_barang'],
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
    _getPermintaanPending();
  }

  Future<void> _submit() async {
    if (_formPenjualanKey.currentState!.validate()) {
      _formPenjualanKey.currentState?.save();

      List<dynamic> selectedPenjualan = [];
      for (var item in listPermintaanPending) {
        if (item['is_checked'] == true) {
          selectedPenjualan.add(item);
        }
      }

      if (widget.onHandleChangeInput != null) {
        widget.onHandleChangeInput!(widget.permintaanId);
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
              children: [
                Expanded(
                  child: Text(
                    'Permintaan',
                    style: TextStyle(
                      fontSize: CustomTheme().fontSize('xl'),
                      fontWeight: CustomTheme().fontWeight('bold'),
                    ),
                  ),
                ),
                listPermintaanPending.isNotEmpty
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
                    children: listPermintaanPending
                        .fold<Map<String, List<dynamic>>>({}, (map, item) {
                          final key = item['referensi_id'].toString();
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
                                          Text(
                                            groupItems.first['no_referensi'],
                                            style: TextStyle(
                                              fontSize:
                                                  CustomTheme().fontSize('lg'),
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          ...groupItems.map((item) {
                                            return Text(
                                              "${item['nama_barang']} - ${item['qty_permintaan']} ${item['nama_satuan']}",
                                              style: TextStyle(
                                                  fontSize: CustomTheme()
                                                      .fontSize('sm')),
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
                                            item['is_checked'] = value;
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
                  // ListView.separated(
                  //   shrinkWrap: true,
                  //   itemCount: listPermintaanPending.length,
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
                  //                       listPermintaanPending[index]
                  //                               ['no_referensi']
                  //                           .toString(),
                  //                       style: TextStyle(
                  //                         fontSize: CustomTheme().fontSize('lg'),
                  //                         fontWeight: FontWeight.w600,
                  //                       ),
                  //                     ),
                  //                     Text(
                  //                       listPermintaanPending[index]
                  //                           ['nama_barang'],
                  //                       style: TextStyle(
                  //                         fontSize: CustomTheme().fontSize('sm'),
                  //                       ),
                  //                     ),
                  //                     Text(
                  //                       '${listPermintaanPending[index]['qty_permintaan'].toString()} ${listPermintaanPending[index]['nama_satuan']}',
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
                  //             value: listPermintaanPending[index]['is_checked'] ??
                  //                 false,
                  //             onChanged: (value) {
                  //               setState(() {
                  //                 listPermintaanPending[index]['is_checked'] =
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

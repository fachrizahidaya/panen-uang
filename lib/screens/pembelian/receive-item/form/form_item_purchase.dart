import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/models/pembelian/purchase_order_provider.dart';
import 'package:provider/provider.dart';

class FormItemPurchase extends StatefulWidget {
  final String pesananId;
  final List<dynamic> arrPesanan;
  final void Function(String)? onHandleChangeInput;

  const FormItemPurchase(
      {super.key,
      required this.arrPesanan,
      required this.pesananId,
      this.onHandleChangeInput});

  @override
  State<FormItemPurchase> createState() => _FormItemPurchaseState();
}

class _FormItemPurchaseState extends State<FormItemPurchase> {
  final GlobalKey<FormState> _formPenerimaanKey = GlobalKey();

  late List<dynamic> barangOption = [];
  late List<dynamic> dataViewPemesanan = [];
  late List<dynamic> satuanPenjualanOption = [];
  late List<dynamic> gudangOption = [];
  late int stokTersedia = 0;
  late List<dynamic> listPesananPending = [];

  Future<void> _getPesananPending() async {
    try {
      await Provider.of<PurchaseOrderProviderService>(context, listen: false)
          .getDataListOption('/${widget.pesananId}/barang/pending', {});
      final result =
          // ignore: use_build_context_synchronously
          Provider.of<PurchaseOrderProviderService>(context, listen: false)
              .dataListOption;

      setState(() {
        for (var item in result[0]) {
          if (widget.arrPesanan.isNotEmpty) {
            // var exist = widget.arrPesanan.firstWhere(
            //   (open) => open['pesanan_pembelian_id'] == item['id'],
            // );

            bool exists = widget.arrPesanan.any(
                (open) => open['pesanan_pembelian_barang_id'] == item['id']);

            if (!exists) {
              listPesananPending.add({
                'id': item['pesanan_pembelian_id'],
                'pesanan_pembelian_id': item['pesanan_pembelian_id'],
                'pesanan_pembelian_barang_id': item['pesanan_pembelian_id'],
                'barang_id': item['barang']['id'],
                'satuan_id': item['satuan']['id'],
                'qty_pesanan': item['qty'],
                'qty_terima': item['qty'] - item['qty_proses'],
                'gudang_id': item['gudang']['id'],
                'nama_gudang': item['gudang']['nama'],
                'is_checked': false,
                'pesanan_pembelian': item['pesanan_pembelian']['nomor'] ?? '',
                'nama_barang': item['barang']['nama'],
                'nama_satuan': item['satuan']['nama'],
              });
            }
          } else {
            listPesananPending.add({
              'id': item['pesanan_pembelian_id'],
              'pesanan_pembelian_id': item['pesanan_pembelian_id'],
              'pesanan_pembelian_barang_id': item['pesanan_pembelian_id'],
              'barang_id': item['barang']['id'],
              'satuan_id': item['satuan']['id'],
              'qty_pesanan': item['qty'],
              'qty_terima': item['qty'] - item['qty_proses'],
              'gudang_id': item['gudang']['id'],
              'nama_gudang': item['gudang']['nama'],
              'is_checked': false,
              'pesanan_pembelian': item['pesanan_pembelian']['nomor'] ?? '',
              'nama_barang': item['barang']['nama'],
              'nama_satuan': item['satuan']['nama'],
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
    _getPesananPending();
  }

  Future<void> _submit() async {
    if (_formPenerimaanKey.currentState!.validate()) {
      _formPenerimaanKey.currentState?.save();

      List<dynamic> selectedPenjualan = [];
      for (var item in listPesananPending) {
        if (item['is_checked'] == true) {
          selectedPenjualan.add(item);
        }
      }
      if (widget.onHandleChangeInput != null) {
        widget.onHandleChangeInput!(widget.pesananId);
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
                    'Pesanan Pembelian',
                    style: TextStyle(
                      fontSize: CustomTheme().fontSize('xl'),
                      fontWeight: CustomTheme().fontWeight('bold'),
                    ),
                  ),
                ),
                listPesananPending.isNotEmpty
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
                  key: _formPenerimaanKey,
                  child: ListView(
                    shrinkWrap: true,
                    children: listPesananPending
                        .fold<Map<String, List<dynamic>>>({}, (map, item) {
                          final key = item['pesanan_pembelian_id'].toString();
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
                                            groupItems
                                                .first['pesanan_pembelian'],
                                            style: TextStyle(
                                              fontSize:
                                                  CustomTheme().fontSize('lg'),
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          ...groupItems.map((item) {
                                            return Text(
                                              "${item['nama_barang']} - ${item['qty_pesanan']} ${item['nama_satuan']}",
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
                  //     ListView.separated(
                  //   shrinkWrap: true,
                  //   itemCount: listPesananPending.length,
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
                  //                       listPesananPending[index]
                  //                               ['pesanan_pembelian']
                  //                           .toString(),
                  //                       style: TextStyle(
                  //                         fontSize: CustomTheme().fontSize('lg'),
                  //                         fontWeight: FontWeight.w600,
                  //                       ),
                  //                     ),
                  //                     Text(
                  //                       listPesananPending[index]['nama_barang'],
                  //                       style: TextStyle(
                  //                         fontSize: CustomTheme().fontSize('sm'),
                  //                       ),
                  //                     ),
                  //                     Text(
                  //                       '${listPesananPending[index]['qty_pesanan'].toString()} ${listPesananPending[index]['nama_satuan']}',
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
                  //             value: listPesananPending[index]['is_checked'] ??
                  //                 false,
                  //             onChanged: (value) {
                  //               setState(() {
                  //                 listPesananPending[index]['is_checked'] = value;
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

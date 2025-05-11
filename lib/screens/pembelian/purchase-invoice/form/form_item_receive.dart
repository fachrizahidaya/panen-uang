import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/models/pembelian/receive_item_provider.dart';
import 'package:provider/provider.dart';

class FormItemReceive extends StatefulWidget {
  final String penerimaanId;
  final List<dynamic> arrPenerimaan;
  // ignore: prefer_typing_uninitialized_variables
  final onHandleChangeInput;
  final void Function(String)? onAddInput;
  // ignore: prefer_typing_uninitialized_variables
  final hitungTotal;
  // ignore: prefer_typing_uninitialized_variables
  final arrItemNotifier;

  const FormItemReceive(
      {super.key,
      required this.arrPenerimaan,
      required this.penerimaanId,
      this.onHandleChangeInput,
      this.onAddInput,
      this.hitungTotal,
      this.arrItemNotifier});

  @override
  State<FormItemReceive> createState() => _FormItemReceiveState();
}

class _FormItemReceiveState extends State<FormItemReceive> {
  final GlobalKey<FormState> _formInvoiceKey = GlobalKey();

  late List<dynamic> barangOption = [];
  late List<dynamic> dataViewInvoice = [];
  late List<dynamic> satuanPenjualanOption = [];
  late List<dynamic> gudangOption = [];
  late int stokTersedia = 0;
  late List<dynamic> listPenerimaanPending = [];

  Future<void> _getPenerimaanPending() async {
    try {
      await Provider.of<ReceiveItemProviderService>(context, listen: false)
          .getDataListOption('/${widget.penerimaanId}/barang/pending', {});
      final result =
          // ignore: use_build_context_synchronously
          Provider.of<ReceiveItemProviderService>(context, listen: false)
              .dataListOption;
      setState(() {
        for (var item in result[0]) {
          final qty = item['qty_pesanan'] ?? 0;
          final hargaSatuan = item['satuan_barang']?['harga_satuan'] ?? 0;
          final diskon = item['diskon'] ?? 0;

          final subtotal = qty * hargaSatuan;
          final total = subtotal - diskon;
          if (widget.arrPenerimaan.isNotEmpty) {
            // var exist = widget.arrPenerimaan.firstWhere(
            //   (open) => open['terima_pembelian_id'] == item['id'],
            // );

            bool exists = widget.arrPenerimaan.any(
                (open) => open['terima_pembelian_barang_id'] == item['id']);

            if (!exists) {
              listPenerimaanPending.add({
                'referensi_no': item['terima_pembelian']['nomor'],
                'referensi_id': item['terima_pembelian_id'],
                'referensi_dari': 'Terima Pembelian',
                'barang_id': item['barang_id'],
                'nama_barang': item['barang']['nama'],
                'harga_satuan': hargaSatuan,
                'id': item['terima_pembelian_id'],
                'terima_pembelian_id': item['terima_pembelian_id'],
                'satuan_id': item['satuan_id'],
                'nama_satuan': item['satuan']['nama'],
                'qty': qty,
                'qty_pesanan': qty,
                'qty_proses': 0,
                'diskon': diskon,
                'subtotal': subtotal,
                'total': total,
                'sku': item['barang']['sku'],
                'nama_gudang': item['gudang']['nama'],
                'gudang_id': item['gudang_id'],
                'is_checked': false,
              });
            }
          } else {
            listPenerimaanPending.add({
              'referensi_no': item['terima_pembelian']['nomor'],
              'referensi_id': item['terima_pembelian_id'],
              'referensi_dari': 'Terima Pembelian',
              'barang_id': item['barang_id'],
              'nama_barang': item['barang']['nama'],
              'harga_satuan': hargaSatuan,
              'id': item['terima_pembelian_id'],
              'terima_pembelian_id': item['terima_pembelian_id'],
              'satuan_id': item['satuan_id'],
              'nama_satuan': item['satuan']['nama'],
              'qty': qty,
              'qty_pesanan': qty,
              'qty_proses': 0,
              'diskon': diskon,
              'subtotal': subtotal,
              'total': total,
              'sku': item['barang']['sku'],
              'nama_gudang': item['gudang']['nama'],
              'gudang_id': item['gudang_id'],
              'is_checked': false,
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
    _getPenerimaanPending();
  }

  Future<void> _submit() async {
    if (_formInvoiceKey.currentState!.validate()) {
      _formInvoiceKey.currentState?.save();

      List<dynamic> selectedPenjualan = [];
      for (var item in listPenerimaanPending) {
        if (item['is_checked'] == true) {
          selectedPenjualan.add(item);
        }
        widget.onHandleChangeInput('subtotal', item['subtotal']);
        widget.onHandleChangeInput('total', item['total']);
        widget.onHandleChangeInput('diskon', item['diskon']);
        widget.hitungTotal();
      }

      if (widget.onAddInput != null) {
        widget.onAddInput!(widget.penerimaanId);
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
                    'Penerimaan Barang',
                    style: TextStyle(
                      fontSize: CustomTheme().fontSize('xl'),
                      fontWeight: CustomTheme().fontWeight('bold'),
                    ),
                  ),
                ),
                listPenerimaanPending.isNotEmpty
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
                  key: _formInvoiceKey,
                  child: ListView(
                    shrinkWrap: true,
                    children: listPenerimaanPending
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
                                            groupItems.first['referensi_no'],
                                            style: TextStyle(
                                              fontSize:
                                                  CustomTheme().fontSize('lg'),
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          ...groupItems.map((item) {
                                            return Text(
                                              "${item['nama_barang']} - ${item['qty']} ${item['nama_satuan']}",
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
                  //   itemCount: listPenerimaanPending.length,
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
                  //                       listPenerimaanPending[index]
                  //                               ['referensi_no']
                  //                           .toString(),
                  //                       style: TextStyle(
                  //                         fontSize: CustomTheme().fontSize('lg'),
                  //                         fontWeight: FontWeight.w600,
                  //                       ),
                  //                     ),
                  //                     Text(
                  //                       listPenerimaanPending[index]
                  //                           ['nama_barang'],
                  //                       style: TextStyle(
                  //                         fontSize: CustomTheme().fontSize('sm'),
                  //                       ),
                  //                     ),
                  //                     Text(
                  //                       '${listPenerimaanPending[index]['qty'].toString()} ${listPenerimaanPending[index]['nama_satuan']}',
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
                  //             value: listPenerimaanPending[index]['is_checked'] ??
                  //                 false,
                  //             onChanged: (value) {
                  //               setState(() {
                  //                 listPenerimaanPending[index]['is_checked'] =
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

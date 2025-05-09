import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/models/pembelian/purchase_payment_provider.dart';
import 'package:provider/provider.dart';

class FormItemInvoice extends StatefulWidget {
  final String fakturId;
  final List<dynamic> arrFaktur;
  final void Function(String)? onHandleChangeInput;

  const FormItemInvoice(
      {super.key,
      required this.arrFaktur,
      required this.fakturId,
      this.onHandleChangeInput});

  @override
  State<FormItemInvoice> createState() => _FormItemInvoiceState();
}

class _FormItemInvoiceState extends State<FormItemInvoice> {
  final GlobalKey<FormState> _formFakturKey = GlobalKey();

  late List<dynamic> listFakturPending = [];
  late String nomorFaktur = '';

  Future<void> _getFakturPending() async {
    try {
      await Provider.of<PurchasePaymentProviderService>(context, listen: false)
          .getDataListOption('/${widget.fakturId}/pending', {});
      final result =
          // ignore: use_build_context_synchronously
          Provider.of<PurchasePaymentProviderService>(context, listen: false)
              .dataListOption;

      if (result.isNotEmpty) {
        setState(() {
          // nomorFaktur = result[0][0]['pembayaran_pembelian']['nomor'];

          for (var item in result[0]) {
            if (widget.arrFaktur.isNotEmpty) {
              // var exist = widget.arrFaktur.where(
              //   (open) => open['pembayaran_pembelian_detail_id'] == item['id'],
              // );
              bool exists = widget.arrFaktur
                  .any((open) => open['referensi_detail_id'] == item['id']);

              if (!exists) {
                listFakturPending.add({
                  'pembayaran_pembelian_id': item['pembayaran_pembelian_id'],
                  'pengiriman_barang_pasgat_detail_id': item['id'],
                  'faktur_id': item['faktur_id'],
                  'no_pembayaran': item['pembayaran_pembelian']['nomor'],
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
              listFakturPending.add({
                'pembayaran_pembelian_id': item['pembayaran_pembelian_id'],
                'pengiriman_barang_pasgat_detail_id': item['id'],
                'faktur_id': item['faktur_id'],
                'no_pembayaran': item['pembayaran_pembelian']['nomor'],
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
    _getFakturPending();
  }

  Future<void> _submit() async {
    if (_formFakturKey.currentState!.validate()) {
      _formFakturKey.currentState?.save();

      List<dynamic> selectedFaktur = [];
      for (var item in listFakturPending) {
        if (item['is_checked'] == true) {
          selectedFaktur.add(item);
        }
      }

      if (widget.onHandleChangeInput != null) {
        widget.onHandleChangeInput!(widget.fakturId);
      }
      Navigator.pop(context, selectedFaktur);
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
                    'Faktur',
                    style: TextStyle(
                      fontSize: CustomTheme().fontSize('xl'),
                      fontWeight: CustomTheme().fontWeight('bold'),
                    ),
                  ),
                ),
                listFakturPending.isNotEmpty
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
                  key: _formFakturKey,
                  child: ListView(
                    shrinkWrap: true,
                    children: listFakturPending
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
                  //   itemCount: listFakturPending.length,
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
                  //                       listFakturPending[index]['nama_barang']
                  //                           .toString(),
                  //                       style: TextStyle(
                  //                         fontSize: CustomTheme().fontSize('lg'),
                  //                         fontWeight: FontWeight.w600,
                  //                       ),
                  //                     ),
                  //                     Text(
                  //                       '${listFakturPending[index]['qty_kirim'].toString()} ${listFakturPending[index]['nama_satuan']}',
                  //                       style: TextStyle(
                  //                         fontSize: CustomTheme().fontSize('sm'),
                  //                       ),
                  //                     ),
                  //                     Text(
                  //                       listFakturPending[index]['nama_gudang'],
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
                  //             value:
                  //                 listFakturPending[index]['is_checked'] ?? false,
                  //             onChanged: (value) {
                  //               setState(() {
                  //                 listFakturPending[index]['is_checked'] = value;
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

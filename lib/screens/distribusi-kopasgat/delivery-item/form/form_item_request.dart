import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/models/distribusi-kopasgat/kopasgat_distribution_provider.dart';
import 'package:provider/provider.dart';

class FormItemRequest extends StatefulWidget {
  final String requestId;
  final List<dynamic> arrRequest;
  const FormItemRequest(
      {super.key, required this.requestId, required this.arrRequest});

  @override
  State<FormItemRequest> createState() => _FormItemRequestState();
}

class _FormItemRequestState extends State<FormItemRequest> {
  final GlobalKey<FormState> _formPesananKey = GlobalKey();

  late List<dynamic> barangOption = [];
  late List<dynamic> dataViewPemesanan = [];
  late List<dynamic> satuanPenjualanOption = [];
  late List<dynamic> gudangOption = [];
  late int stokTersedia = 0;
  late List<dynamic> listPermintaanPending = [];

  Future<void> _getPermintaanPending() async {
    try {
      await Provider.of<KopasgatDistributionProvider>(context, listen: false)
          .getDataListOption(
              '/permintaan-barang-kopasgat/${widget.requestId}/barang/pending',
              {});
      final result =
          // ignore: use_build_context_synchronously
          Provider.of<KopasgatDistributionProvider>(context, listen: false)
              .dataListOption;

      setState(() {
        for (var item in result[0]) {
          if (widget.arrRequest.isNotEmpty) {
            var exist = widget.arrRequest.firstWhere(
              (open) => open['referensi_detail_id'] == item['id'],
            );

            if (exist == null) {
              listPermintaanPending.add({
                'nama_referensi': "Permintaan Barang",
                'no_referensi': item['permintaan_barang_kopasgat']['nomor'],
                'referensi_id': item['permintaan_barang_kopasgat']['id'],
                'referensi_detail_id': item['id'],
                'barang_id': item['barang_id'],
                'no_pesanan': item['permintaan_barang_kopasgat']['nomor'],
                'alamat_pengiriman': item['permintaan_barang_kopasgat']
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
              'no_referensi': item['permintaan_barang_kopasgat']['nomor'],
              'referensi_id': item['permintaan_barang_kopasgat']['id'],
              'referensi_detail_id': item['id'],
              'barang_id': item['barang_id'],
              'no_pesanan': item['permintaan_barang_kopasgat']['nomor'],
              'alamat_pengiriman': item['permintaan_barang_kopasgat']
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
    if (_formPesananKey.currentState!.validate()) {
      _formPesananKey.currentState?.save();

      List<dynamic> selectedPenjualan = [];
      for (var item in listPermintaanPending) {
        if (item['is_checked'] == true) {
          selectedPenjualan.add(item);
        }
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
                key: _formPesananKey,
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: listPermintaanPending.length,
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
                                      listPermintaanPending[index]
                                              ['no_referensi']
                                          .toString(),
                                      style: TextStyle(
                                        fontSize: CustomTheme().fontSize('lg'),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      listPermintaanPending[index]
                                          ['nama_barang'],
                                      style: TextStyle(
                                        fontSize: CustomTheme().fontSize('sm'),
                                      ),
                                    ),
                                    Text(
                                      '${listPermintaanPending[index]['qty_permintaan'].toString()} ${listPermintaanPending[index]['nama_satuan']}',
                                      style: TextStyle(
                                        fontSize: CustomTheme().fontSize('sm'),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Checkbox(
                            value: listPermintaanPending[index]['is_checked'] ??
                                false,
                            onChanged: (value) {
                              setState(() {
                                listPermintaanPending[index]['is_checked'] =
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

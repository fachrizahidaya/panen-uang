import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/button/custom_floating_action_button.dart';
import 'package:panen_uang_app/components/popup/confirm_popup.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/helpers/helper.dart';
import 'package:panen_uang_app/screens/penjualan/terima_penjualan/form/form_barang.dart';
import 'package:panen_uang_app/screens/penjualan/terima_penjualan/form/form_penjualan.dart';

class TabFormPenjualan extends StatefulWidget {
  // ignore: prefer_typing_uninitialized_variables
  final formData;
  final List<dynamic> arrPenjualan;
  final Function hitungTotal;
  // ignore: prefer_typing_uninitialized_variables
  final onHandleChangeInput;

  const TabFormPenjualan(
      {super.key,
      required this.arrPenjualan,
      this.formData,
      required this.hitungTotal,
      this.onHandleChangeInput});

  @override
  State<TabFormPenjualan> createState() => _TabFormPenjualanState();
}

class _TabFormPenjualanState extends State<TabFormPenjualan> {
  late List<dynamic> data = [];

  _addPenjualan() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(16),
        ),
      ),
      enableDrag: true,
      isDismissible: false,
      isScrollControlled: true,
      builder: (BuildContext context) {
        return FormPenjualan(
          pasgatId: widget.formData['pasgat_id'],
          arrPenjualan: widget.arrPenjualan,
        );
      },
    ).then((value) => value != null
        ? setState(() {
            widget.arrPenjualan.add(value);
          })
        : null);
  }

  _deletePenjualan(index) {
    showDialog(
      context: context,
      builder: (context) {
        return ConfirmPopup(
          title: 'Hapus Penjualan',
          message: 'Anda yakin ingin menghapus data ini?',
          actionNo: () => Navigator.pop(context),
          actionYes: () => setState(
            () {
              widget.arrPenjualan.removeAt(index);
              Navigator.pop(context);
            },
          ),
        );
      },
    );
  }

  _editItem(index) {
    final editItem = widget.arrPenjualan[index];

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(16),
        ),
      ),
      enableDrag: true,
      isDismissible: false,
      isScrollControlled: true,
      builder: (BuildContext context) {
        return FormBarang(
          formData: widget.formData,
          onHandleChangeInput: widget.onHandleChangeInput,
          hitungTotal: widget.hitungTotal,
          editBarang: editItem,
        );
      },
    ).then((value) => value != null
        ? setState(() {
            widget.arrPenjualan[index] = value;
          })
        : null);
  }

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
                return GestureDetector(
                  onTap: () => _editItem(index),
                  child: Card(
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      child: GestureDetector(
                        onTap: () => _editItem(index),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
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
                            // Container(
                            //   alignment: Alignment.topRight,
                            //   child: Text(
                            //     Helper().currencyFormat(
                            //         data[index]['total_pembayaran']),
                            //     style: const TextStyle(
                            //       fontSize: 20,
                            //       fontWeight: FontWeight.w600,
                            //     ),
                            //   ),
                            // ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Penjualan Dibayar',
                                ),
                                Text(
                                  Helper().currencyFormat(
                                      data[index]['total_pembayaran'] ?? 0),
                                  style: TextStyle(
                                    fontSize: CustomTheme().fontSize('lg'),
                                    fontWeight:
                                        CustomTheme().fontWeight('semibold'),
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Jumlah Pembayaran',
                                ),
                                Text(
                                  Helper().currencyFormat(
                                      data[index]['total_pembayaran'] ?? 0),
                                  style: TextStyle(
                                    fontSize: CustomTheme().fontSize('lg'),
                                    fontWeight:
                                        CustomTheme().fontWeight('semibold'),
                                  ),
                                ),
                              ],
                            ),
                            // Bottom delete button
                            Align(
                              alignment: Alignment.centerRight,
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                  foregroundColor: Colors.white,
                                ),
                                onPressed: () => _deletePenjualan(index),
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.white,
                                ),
                                label: const Text("Hapus"),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
              separatorBuilder: (BuildContext context, int index) {
                return CustomTheme().vGap('xl');
              },
            )
          : Center(
              child: widget.formData['pasgat_id'] != null
                  ? const Text('No data')
                  : const Text(
                      'Silakan pilih pasgat terlebih dahulu untuk menambah data penjualan yang akan dibayar',
                      textAlign: TextAlign.center,
                    ),
            ),
      floatingActionButton: Visibility(
        visible: widget.formData['pasgat_id'] != null,
        child: CustomFloatingActionButton(
          onPressed: _addPenjualan,
          icon: const Icon(
            Icons.add,
            color: Colors.white,
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}

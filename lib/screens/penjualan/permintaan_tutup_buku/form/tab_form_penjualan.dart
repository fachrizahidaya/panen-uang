import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/badge.dart';
import 'package:panen_uang_app/components/button/custom_floating_action_button.dart';
import 'package:panen_uang_app/components/popup/confirm_popup.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/helpers/helper.dart';
import 'package:panen_uang_app/screens/penjualan/permintaan_tutup_buku/form/form_penjualan.dart';

class TabFormPenjualan extends StatefulWidget {
  final List<dynamic> arrPenjualan;
  final Function hitungTotal;
  // ignore: prefer_typing_uninitialized_variables
  final onHandleChangeInput;

  const TabFormPenjualan(
      {super.key,
      required this.arrPenjualan,
      this.onHandleChangeInput,
      required this.hitungTotal});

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
          arrPenjualan: widget.arrPenjualan,
          onHandleChangeInput: widget.onHandleChangeInput,
          hitungTotal: widget.hitungTotal,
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
                  child: Card(
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          GestureDetector(
                              child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    data[index]['nomor'].toString(),
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  CustomBadge(
                                    label: data[index]['status'].toString(),
                                    size: 'xs',
                                    bgColor: CustomTheme().statusColor(
                                      data[index]['status'].toString(),
                                    ),
                                    textColor: CustomTheme().statusTextColor(
                                      data[index]['status'].toString(),
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                Helper().dateConvert(
                                  DateTime.parse(
                                    data[index]['tanggal'].toString(),
                                  ),
                                ),
                              ),
                              const SizedBox(
                                height: 4,
                              ),
                              Container(
                                alignment: Alignment.centerRight,
                                child: Text(
                                  Helper().currencyFormat(data[index]['total']),
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              CustomTheme().vGap('md'),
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
                          )),
                        ],
                      ),
                    ),
                  ),
                );
              },
              separatorBuilder: (BuildContext context, int index) {
                return CustomTheme().vGap('xl');
              },
            )
          : const Center(
              child: Text('No Data'),
            ),
      floatingActionButton: CustomFloatingActionButton(
        onPressed: _addPenjualan,
        icon: const Icon(
          Icons.add,
          color: Colors.white,
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}

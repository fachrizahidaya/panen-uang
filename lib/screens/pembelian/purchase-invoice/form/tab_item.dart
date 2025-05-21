import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/form/form_dropdown.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/helpers/helper.dart';
import 'package:panen_uang_app/models/pembelian/receive_item_provider.dart';
import 'package:panen_uang_app/screens/pembelian/purchase-invoice/form/form_item_receive.dart';
import 'package:provider/provider.dart';

class TabItem extends StatefulWidget {
  // ignore: prefer_typing_uninitialized_variables
  final formData;
  final List<dynamic> arrItem;
  // ignore: prefer_typing_uninitialized_variables
  final onHandleChangeInput;
  // ignore: prefer_typing_uninitialized_variables
  final arrItemNotifier;
  final Function hitungTotal;

  const TabItem(
      {super.key,
      required this.arrItem,
      required this.formData,
      this.onHandleChangeInput,
      required this.hitungTotal,
      this.arrItemNotifier});

  @override
  State<TabItem> createState() => _TabItemState();
}

class _TabItemState extends State<TabItem> {
  late List<dynamic> data = [];
  late List<dynamic> arrPenerimaan = [];
  late List<dynamic> penerimaanOnprogressOption = [];
  late List<dynamic> arrSelected = [];

  List<dynamic> get filteredPenerimaanOptions {
    return penerimaanOnprogressOption
        .where((item) => !arrSelected.contains(item['value'].toString()))
        .toList();
  }

  Future<void> _getPenerimaanOnprogressOption(supplierId) async {
    await Provider.of<ReceiveItemProviderService>(context, listen: false)
        .getDataListOption(
            '/on-progress', {'pemasok_id': supplierId.toString()});
    final result =
        // ignore: use_build_context_synchronously
        Provider.of<ReceiveItemProviderService>(context, listen: false)
            .dataListOption;
    setState(() {
      if (result.isNotEmpty) {
        penerimaanOnprogressOption = result[0];
      } else {
        penerimaanOnprogressOption = [];
      }
    });
  }

  Future<void> _addPermintaanSelected(dynamic requestId) async {
    final id = int.tryParse(requestId);
    if (id != null && !arrSelected.contains(id)) {
      setState(() {
        arrSelected.add(id);
        // widget.hitungTotal();
      });
    }
  }

  Future<void> _getPenerimaanPending(penerimaanId) async {
    final id = int.tryParse(penerimaanId.toString());

    if (id != null && arrSelected.contains(id)) {
      return;
    }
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
        return FormItemReceive(
          arrPenerimaan: arrPenerimaan,
          penerimaanId: penerimaanId.toString(),
          onHandleChangeInput: widget.onHandleChangeInput,
          onAddInput: _addPermintaanSelected,
          hitungTotal: widget.hitungTotal,
        );
      },
    ).then((value) => value != null
        ? setState(() {
            widget.arrItem.addAll(value);
            widget.arrItemNotifier.value = List.from(widget.arrItem);
          })
        : null);
  }

  // _editItem(index) {
  //   final editItem = widget.arrItem[index];

  //   showModalBottomSheet(
  //     context: context,
  //     shape: const RoundedRectangleBorder(
  //       borderRadius: BorderRadius.vertical(
  //         top: Radius.circular(16),
  //       ),
  //     ),
  //     enableDrag: true,
  //     isDismissible: false,
  //     isScrollControlled: true,
  //     builder: (BuildContext context) {
  //       return FormItem(
  //         formData: widget.formData,
  //         editBarang: editItem,
  //         onHandleChangeInput: widget.onHandleChangeInput,
  //         hitungTotal: widget.hitungTotal,
  //       );
  //     },
  //   ).then((value) => value != null
  //       ? setState(() {
  //           widget.arrItem[index] = value;
  //         })
  //       : null);
  // }

  void _deleteItem(int index) {
    final deleteItem = widget.arrItem[index];
    final referensiId = deleteItem['terima_pembelian_id'];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Item'),
        content: const Text('Apakah Anda yakin ingin menghapus item ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                widget.arrItem.removeAt(index);

                // Remove referensi_id from arrSelected if it exists
                if (referensiId != null && arrSelected.contains(referensiId)) {
                  arrSelected.remove(referensiId);
                }

                widget.arrItemNotifier.value = List.from(widget.arrItem);
              });

              Navigator.pop(context);
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    // widget.arrItemNotifier.addListener(widget.hitungTotal);
    _getPenerimaanOnprogressOption(widget.formData['pemasok_id']);
  }

  @override
  Widget build(BuildContext context) {
    final List<dynamic> data = widget.arrItem;

    return Scaffold(
      backgroundColor: const Color(0xFFEBEBEB),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: CustomTheme().padding('md'),
            child: FormDropdown(
              label: 'Penerimaan',
              options: filteredPenerimaanOptions,
              onChange: (value) {
                _getPenerimaanPending(value);
              },
              selectedValue: null,
            ),
          ),
          Expanded(
            child: data.isNotEmpty
                ? ListView.separated(
                    scrollDirection: Axis.vertical,
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount: data.length,
                    shrinkWrap: true,
                    padding: const EdgeInsets.all(16),
                    itemBuilder: (context, index) {
                      return GestureDetector(
                        // onTap: () => _editItem(index),
                        child: Card(
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                GestureDetector(
                                  // onTap: () => _editItem(index),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      if (data[index]['terima_pembelian'] !=
                                          null)
                                        Text(
                                          data[index]['terima_pembelian']
                                              .toString(),
                                          style: TextStyle(
                                            fontSize:
                                                CustomTheme().fontSize('lg'),
                                            fontWeight: CustomTheme()
                                                .fontWeight('semibold'),
                                          ),
                                        ),
                                      Text(
                                        data[index]['nama_barang'].toString(),
                                        style: TextStyle(
                                          fontSize:
                                              CustomTheme().fontSize('lg'),
                                          fontWeight: CustomTheme()
                                              .fontWeight('semibold'),
                                        ),
                                      ),
                                      CustomTheme().vGap('md'),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          const Text(
                                            'Qty',
                                          ),
                                          Text(
                                            '${data[index]['qty']} Pcs',
                                          ),
                                        ],
                                      ),
                                      CustomTheme().vGap('md'),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          const Text(
                                            'Harga Satuan',
                                          ),
                                          Text(
                                            Helper().currencyFormat(
                                              num.tryParse(data[index]
                                                          ['harga_satuan']
                                                      .toString()) ??
                                                  0,
                                            ),
                                            style: TextStyle(
                                              fontSize:
                                                  CustomTheme().fontSize('lg'),
                                              fontWeight: CustomTheme()
                                                  .fontWeight('semibold'),
                                            ),
                                          ),
                                        ],
                                      ),
                                      CustomTheme().vGap('md'),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          const Text(
                                            'Total',
                                          ),
                                          Text(
                                            Helper().currencyFormat(data[index]
                                                        ['harga_satuan'] *
                                                    data[index]['qty'] ??
                                                0),
                                            style: TextStyle(
                                              fontSize:
                                                  CustomTheme().fontSize('lg'),
                                              fontWeight: CustomTheme()
                                                  .fontWeight('semibold'),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 16),
                                      // Bottom delete button
                                      Align(
                                        alignment: Alignment.centerRight,
                                        child: ElevatedButton.icon(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.red,
                                            foregroundColor: Colors.white,
                                          ),
                                          onPressed: () => _deleteItem(index),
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
          ),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}

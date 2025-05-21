import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/button/custom_floating_action_button.dart';
import 'package:panen_uang_app/components/form/form_dropdown.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/models/pembelian/purchase_order_provider.dart';
import 'package:panen_uang_app/screens/pembelian/receive-item/form/form_item.dart';
import 'package:panen_uang_app/screens/pembelian/receive-item/form/form_item_purchase.dart';
import 'package:provider/provider.dart';

class TabItem extends StatefulWidget {
  // ignore: prefer_typing_uninitialized_variables
  final formData;
  final List<dynamic> arrItem;

  const TabItem({super.key, required this.arrItem, required this.formData});

  @override
  State<TabItem> createState() => _TabItemState();
}

class _TabItemState extends State<TabItem> {
  late List<dynamic> data = [];
  late List<dynamic> arrPesanan = [];
  late List<dynamic> pesananOnprogressOption = [];
  late List<dynamic> arrSelected = [];

  List<dynamic> get filteredPesananOptions {
    return pesananOnprogressOption
        .where((item) => !arrSelected.contains(item['value'].toString()))
        .toList();
  }

  Future<void> _getPesananOnprogressOption(supplierId) async {
    await Provider.of<PurchaseOrderProviderService>(context, listen: false)
        .getDataListOption(
            '/on-progress', {'pemasok_id': supplierId.toString()});
    final result =
        // ignore: use_build_context_synchronously
        Provider.of<PurchaseOrderProviderService>(context, listen: false)
            .dataListOption;
    setState(() {
      if (result.isNotEmpty) {
        pesananOnprogressOption = result[0];
      } else {
        pesananOnprogressOption = [];
      }
    });
  }

  Future<void> _addPesananSelected(dynamic requestId) async {
    final id = int.tryParse(requestId);
    if (id != null && !arrSelected.contains(id)) {
      setState(() {
        arrSelected.add(id);
      });
    }
  }

  Future<void> _getPesananPending(pesananId) async {
    final id = int.tryParse(pesananId.toString());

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
        return FormItemPurchase(
          pesananId: pesananId.toString(),
          arrPesanan: arrPesanan,
          onHandleChangeInput: _addPesananSelected,
        );
      },
    ).then((value) => value != null
        ? setState(() {
            widget.arrItem.addAll(value);
          })
        : null);
  }

  _addItem() {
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
        return FormItem(
          formData: widget.formData,
        );
      },
    ).then((value) => value != null
        ? setState(() {
            widget.arrItem.add(value);
          })
        : null);
  }

  _editItem(index) {
    final editItem = widget.arrItem[index];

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
        return FormItem(formData: widget.formData, editBarang: editItem);
      },
    ).then((value) => value != null
        ? setState(() {
            widget.arrItem[index] = value;
          })
        : null);
  }

  void _deleteItem(int index) {
    final deleteItem = widget.arrItem[index];
    final referensiId = deleteItem['pesanan_pembelian_id'];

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
    _getPesananOnprogressOption(widget.formData['pemasok_id']);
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
              label: 'Pilih nomor pesanan',
              options: filteredPesananOptions,
              onChange: (value) {
                _getPesananPending(value);
              },
              selectedValue: null,
              req: false,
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
                        onTap: () => _editItem(index),
                        child: Card(
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                GestureDetector(
                                  onTap: () => _editItem(index),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      if (data[index]['pesanan_pembelian'] !=
                                          null)
                                        Text(
                                          data[index]['pesanan_pembelian']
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
                                            'Qty Pesanan',
                                          ),
                                          Text(
                                            '${data[index]['qty_pesanan'] ?? data[index]['qty_terima']} Pcs',
                                          ),
                                        ],
                                      ),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          const Text(
                                            'Qty Terima',
                                          ),
                                          Text(
                                            '${data[index]['qty_terima']} Pcs',
                                          ),
                                        ],
                                      ),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          const Text(
                                            'Gudang',
                                          ),
                                          Text(
                                              data[index]['nama_gudang'] ?? ''),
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
      floatingActionButton: CustomFloatingActionButton(
        onPressed: _addItem,
        icon: const Icon(
          Icons.add,
          color: Colors.white,
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}

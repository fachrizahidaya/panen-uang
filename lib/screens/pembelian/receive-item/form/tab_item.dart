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

  @override
  void initState() {
    super.initState();
    _getPesananOnprogressOption(widget.formData['pemasok_id']);
  }

  @override
  Widget build(BuildContext context) {
    final List<dynamic> data = widget.arrItem;

    return Scaffold(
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
                        // onTap: () => _editBarang(index),
                        child: Card(
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                data[index]['no_referensi'] != null
                                    ? Text(
                                        data[index]['no_referensi'].toString(),
                                        style: TextStyle(
                                          fontSize:
                                              CustomTheme().fontSize('lg'),
                                          fontWeight: CustomTheme()
                                              .fontWeight('semibold'),
                                        ),
                                      )
                                    : SizedBox(),
                                Text(
                                  data[index]['nama_barang'].toString(),
                                  style: TextStyle(
                                    fontSize: CustomTheme().fontSize('lg'),
                                    fontWeight:
                                        CustomTheme().fontWeight('semibold'),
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
                                      '${data[index]['qty_pesanan']} Pcs',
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
                                    Text(data[index]['nama_gudang'] ?? ''),
                                  ],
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

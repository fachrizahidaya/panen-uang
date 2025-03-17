import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/form/form_dropdown.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/helpers/helper.dart';
import 'package:panen_uang_app/models/pembelian/receive_item_provider.dart';
import 'package:panen_uang_app/screens/pembelian/purchase-invoice/form/form_item.dart';
import 'package:panen_uang_app/screens/pembelian/purchase-invoice/form/form_item_receive.dart';
import 'package:provider/provider.dart';

class TabItem extends StatefulWidget {
  // ignore: prefer_typing_uninitialized_variables
  final formData;
  final List<dynamic> arrItem;
  final onHandleChangeInput;

  const TabItem(
      {super.key,
      required this.arrItem,
      required this.formData,
      this.onHandleChangeInput});

  @override
  State<TabItem> createState() => _TabItemState();
}

class _TabItemState extends State<TabItem> {
  late List<dynamic> data = [];
  late List<dynamic> arrPenerimaan = [];
  late List<dynamic> penerimaanOnprogressOption = [];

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

  Future<void> _getPenerimaanPending(penerimaanId) async {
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
        );
      },
    ).then((value) => value != null
        ? setState(() {
            widget.arrItem.addAll(value);
          })
        : null);
  }

  _editBarang(index) {
    final editBarang = widget.arrItem[index];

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
        return FormItem(formData: widget.formData, editBarang: editBarang);
      },
    ).then((value) => value != null
        ? setState(() {
            widget.arrItem[index] = value;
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
        return const FormItem();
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
    _getPenerimaanOnprogressOption(widget.formData['pemasok_id']);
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
              label: 'Penerimaan',
              options: penerimaanOnprogressOption,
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
                        // onTap: () => _editBarang(index),
                        child: Card(
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  data[index]['referensi_no'].toString(),
                                  style: TextStyle(
                                    fontSize: CustomTheme().fontSize('lg'),
                                    fontWeight:
                                        CustomTheme().fontWeight('semibold'),
                                  ),
                                ),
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
                                      'Qty',
                                    ),
                                    Text(
                                      '${data[index]['qty']} Pcs',
                                    ),
                                  ],
                                ),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      'Harga Satuan',
                                    ),
                                    Text(
                                      Helper().currencyFormat(
                                          data[index]['harga_satuan'] ?? 0),
                                      style: TextStyle(
                                        fontSize: CustomTheme().fontSize('lg'),
                                        fontWeight: CustomTheme()
                                            .fontWeight('semibold'),
                                      ),
                                    ),
                                  ],
                                ),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      'Total',
                                    ),
                                    Text(
                                      Helper().currencyFormat(
                                          data[index]['total'] ?? 0),
                                      style: TextStyle(
                                        fontSize: CustomTheme().fontSize('lg'),
                                        fontWeight: CustomTheme()
                                            .fontWeight('semibold'),
                                      ),
                                    ),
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
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}

import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/button/custom_floating_action_button.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/helpers/helper.dart';
import 'package:panen_uang_app/screens/pembelian/purchase-order/form/form_item.dart';

class TabItem extends StatefulWidget {
  final List<dynamic> arrItem;
  // ignore: prefer_typing_uninitialized_variables
  final formData;
  final Function hitungTotal;
  // ignore: prefer_typing_uninitialized_variables
  final onHandleChangeInput;
  final Function(List<dynamic>) onItemListChanged;

  const TabItem({
    super.key,
    required this.arrItem,
    required this.formData,
    required this.hitungTotal,
    this.onHandleChangeInput,
    required this.onItemListChanged,
  });

  @override
  State<TabItem> createState() => _TabItemState();
}

class _TabItemState extends State<TabItem> {
  late List<dynamic> data = [];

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
          onHandleChangeInput: widget.onHandleChangeInput,
          hitungTotal: widget.hitungTotal,
        );
      },
    ).then((value) => value != null
        ? setState(() {
            widget.arrItem.add(value);
            widget.hitungTotal();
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
        return FormItem(
          formData: widget.formData,
          editBarang: editItem,
          onHandleChangeInput: widget.onHandleChangeInput,
          hitungTotal: widget.hitungTotal,
        );
      },
    ).then((value) => value != null
        ? setState(() {
            widget.arrItem[index] = value;
          })
        : null);
  }

  void _deleteItem(int index) {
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
              });
              Navigator.pop(context);
              widget.hitungTotal(); // 🔥 Trigger subtotal/diskon recalculation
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
  }

  @override
  Widget build(BuildContext context) {
    final List<dynamic> data = widget.arrItem;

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
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            GestureDetector(
                              onTap: () => _editItem(index),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    data[index]['nama_barang'] != null
                                        ? data[index]['nama_barang'].toString()
                                        : data[index]['barang']['nama']
                                            .toString(),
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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "${data[index]['qty']} X ${Helper().numberFormat(data[index]['harga_satuan'])}",
                                      ),
                                      Text(
                                        "Dis. ${Helper().numberFormat(data[index]['diskon'])}",
                                      ),
                                      Text(
                                        Helper()
                                            .numberFormat(data[index]['total']),
                                        style: TextStyle(
                                          fontWeight: CustomTheme()
                                              .fontWeight('semibold'),
                                        ),
                                      ),
                                    ],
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
                    ));
              },
              separatorBuilder: (BuildContext context, int index) {
                return CustomTheme().vGap('sm');
              },
            )
          : const Center(
              child: Text('No Data'),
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

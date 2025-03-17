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

  const TabItem(
      {super.key,
      required this.arrItem,
      required this.formData,
      required this.hitungTotal});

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
  }

  @override
  Widget build(BuildContext context) {
    final List<dynamic> data = widget.arrItem;

    return Scaffold(
      body: data.isNotEmpty
          ? ListView.separated(
              scrollDirection: Axis.vertical,
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: data.length,
              shrinkWrap: true,
              padding: const EdgeInsets.all(16),
              itemBuilder: (context, index) {
                return Card(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          data[index]['nama_barang'].toString(),
                          style: TextStyle(
                            fontSize: CustomTheme().fontSize('lg'),
                            fontWeight: CustomTheme().fontWeight('semibold'),
                          ),
                        ),
                        CustomTheme().vGap('md'),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "${data[index]['qty']} X ${Helper().numberFormat(data[index]['harga_satuan'])}",
                            ),
                            Text(
                              "Dis. ${Helper().numberFormat(data[index]['diskon'])}",
                            ),
                            Text(
                              Helper().numberFormat(data[index]['total']),
                              style: TextStyle(
                                fontWeight:
                                    CustomTheme().fontWeight('semibold'),
                              ),
                            ),
                          ],
                        ),
                        CustomTheme().vGap('md'),
                      ],
                    ),
                  ),
                );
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

import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/button/custom_floating_action_button.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/screens/persediaan/supply-adjustment/form/form_item.dart';

class TabItem extends StatefulWidget {
  final List<dynamic> arrItem;

  const TabItem({super.key, required this.arrItem});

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
                          data[index]['barang']['nama'].toString(),
                          style: TextStyle(
                            fontSize: CustomTheme().fontSize('lg'),
                            fontWeight: CustomTheme().fontWeight('semibold'),
                          ),
                        ),
                        CustomTheme().vGap('md'),
                        Text(
                          "Qty: ${data[index]['qty']} ${(data[index]['satuan']['nama'].toString())}",
                        ),
                        CustomTheme().vGap('md'),
                        Text(
                          "Tipe: ${(data[index]['tipe'])}",
                          style: TextStyle(
                            fontSize: CustomTheme().fontSize('lg'),
                            fontWeight: CustomTheme().fontWeight('semibold'),
                          ),
                        ),
                        CustomTheme().vGap('md'),
                        Text(
                          data[index]['gudang']['nama'].toString(),
                          style: TextStyle(
                            fontSize: CustomTheme().fontSize('lg'),
                            fontWeight: CustomTheme().fontWeight('semibold'),
                          ),
                        ),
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

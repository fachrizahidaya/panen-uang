import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/button/custom_floating_action_button.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/helpers/helper.dart';
import 'package:panen_uang_app/screens/persediaan/item/form/form_supply_sales.dart';

class TabSupplySales extends StatefulWidget {
  final List<dynamic> arrItem;
  // ignore: prefer_typing_uninitialized_variables
  final formData;
  // ignore: prefer_typing_uninitialized_variables
  final onHandleChangeInput;

  const TabSupplySales(
      {super.key,
      required this.arrItem,
      this.formData,
      this.onHandleChangeInput});

  @override
  State<TabSupplySales> createState() => _TabSupplySalesState();
}

class _TabSupplySalesState extends State<TabSupplySales> {
  late List<dynamic> data = [];

  late List<dynamic> unitOption = [];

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
        return FormSupplySales(
          formData: widget.formData,
          onHandleChangeInput: widget.onHandleChangeInput,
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
      backgroundColor: const Color(0xFFEBEBEB),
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
                          // data[index]['satuan']['nama']
                          //     ? data[index]['satuan']['nama'].toString()
                          //     :
                          data[index]['nama_satuan'].toString(),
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
                              Helper().numberFormat(
                                  data[index]['harga_satuan'] ?? 0),
                              style: TextStyle(
                                fontWeight:
                                    CustomTheme().fontWeight('semibold'),
                              ),
                            ),
                            // Text(
                            //   (data[index]['konversi']),
                            // ),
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

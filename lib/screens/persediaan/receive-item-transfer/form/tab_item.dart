import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/models/persediaan/item_transfer_provider.dart';
import 'package:panen_uang_app/screens/persediaan/receive-item-transfer/form/form_item.dart';
import 'package:provider/provider.dart';

class TabItem extends StatefulWidget {
  // ignore: prefer_typing_uninitialized_variables
  final formData;
  final List<dynamic> arrItem;
  // ignore: prefer_typing_uninitialized_variables
  final onHandleChangeInput;

  const TabItem(
      {super.key,
      required this.formData,
      required this.arrItem,
      this.onHandleChangeInput});

  @override
  State<TabItem> createState() => _TabItemState();
}

class _TabItemState extends State<TabItem> {
  late List<dynamic> data = [];
  late List<dynamic> arrPemindahan = [];
  late List<dynamic> pemindahanOnProgressOption = [];

  Future<void> _getBarangOption(pemindahanId) async {
    try {
      await Provider.of<ItemTransferProviderService>(context, listen: false)
          .getDataView(pemindahanId.toString());

      final List<dynamic> tempBarang =
          // ignore: use_build_context_synchronously
          Provider.of<ItemTransferProviderService>(context, listen: false)
              .dataView;

      setState(() {
        widget.formData['barang'] = tempBarang[0]['detail'];
        widget.onHandleChangeInput('barang', widget.formData['barang']);
      });
    } catch (e) {
      throw Exception("Error get gudang tujuan option: $e");
    }
  }

  _editItem(index) {
    final editItem = widget.formData['barang'][index];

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
        );
      },
    ).then((value) => value != null
        ? setState(() {
            widget.arrItem[index] = value;
          })
        : null);
  }

  @override
  void initState() {
    super.initState();
    _getBarangOption(widget.formData['detail']);
  }

  @override
  Widget build(BuildContext context) {
    final List<dynamic> data = widget.formData['barang'];

    return Scaffold(
      backgroundColor: const Color(0xFFEBEBEB),
      body: Column(
        children: [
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
                                          Text(
                                            data[index]['barang']['nama']
                                                .toString(),
                                            style: TextStyle(
                                              fontSize:
                                                  CustomTheme().fontSize('lg'),
                                              fontWeight: CustomTheme()
                                                  .fontWeight('semibold'),
                                            ),
                                          ),
                                          CustomTheme().vGap('md'),
                                          Text(
                                            "Qty Kirim: ${data[index]['qty']} ${data[index]['satuan']['nama']}",
                                          ),
                                          CustomTheme().vGap('md'),
                                          Text(
                                            "Qty Terima: ${data[index]['qty_terima']} ${data[index]['satuan']['nama']}",
                                          ),
                                        ],
                                      )),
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
          )
        ],
      ),
    );
  }
}

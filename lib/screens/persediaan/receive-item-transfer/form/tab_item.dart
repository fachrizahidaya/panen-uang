import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/models/persediaan/item_transfer_provider.dart';
import 'package:provider/provider.dart';

class TabItem extends StatefulWidget {
  // ignore: prefer_typing_uninitialized_variables
  final formData;

  const TabItem({super.key, required this.formData});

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
      });
    } catch (e) {
      throw Exception("Error get gudang tujuan option: $e");
    }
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
                          child: Card(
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
                                  fontWeight:
                                      CustomTheme().fontWeight('semibold'),
                                ),
                              ),
                              CustomTheme().vGap('md'),
                              Text(
                                "${data[index]['qty']} ${data[index]['satuan']['nama']}",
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
          )
        ],
      ),
    );
  }
}

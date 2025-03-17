import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/button/custom_floating_action_button.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/screens/distribusi-pasgat/permintaan_barang/form/form_barang.dart';

class TabFormBarang extends StatefulWidget {
  final List<dynamic> arrBarang;
  const TabFormBarang({
    super.key,
    required this.arrBarang,
  });

  @override
  State<TabFormBarang> createState() => _TabFormBarangState();
}

class _TabFormBarangState extends State<TabFormBarang> {
  late List<dynamic> data = [];

  _addBarang() {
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
        return const FormBarang();
      },
    ).then((value) => value != null
        ? setState(() {
            widget.arrBarang.add(value);
          })
        : null);
  }

  _editBarang(index) {
    final editBarang = widget.arrBarang[index];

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
        return FormBarang(editBarang: editBarang);
      },
    ).then((value) => value != null
        ? setState(() {
            widget.arrBarang[index] = value;
          })
        : null);
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final List<dynamic> data = widget.arrBarang;
    return Scaffold(
      body: data.isNotEmpty
          ? ListView.separated(
              scrollDirection: Axis.vertical,
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: data.length,
              shrinkWrap: true,
              padding: const EdgeInsets.all(16),
              itemBuilder: (context, index) {
                return GestureDetector(
                  onTap: () => _editBarang(index),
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
                              fontWeight: CustomTheme().fontWeight('semibold'),
                            ),
                          ),
                          CustomTheme().vGap('md'),
                          Text(
                            '${data[index]['qty']} Pcs',
                          ),
                          Text(
                            data[index]['nama_gudang'],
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
      floatingActionButton: Visibility(
        child: CustomFloatingActionButton(
          onPressed: _addBarang,
          icon: const Icon(
            Icons.add,
            color: Colors.white,
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}

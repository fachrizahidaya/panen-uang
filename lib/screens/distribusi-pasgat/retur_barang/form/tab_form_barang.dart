import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/button/custom_floating_action_button.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/models/distribusi-pasgat/distribusi_pasgat_provider.dart';
import 'package:panen_uang_app/screens/distribusi-pasgat/retur_barang/form/form_barang.dart';
import 'package:provider/provider.dart';

class TabFormBarang extends StatefulWidget {
  // ignore: prefer_typing_uninitialized_variables
  final formData;
  final List<dynamic> arrBarang;
  const TabFormBarang({
    super.key,
    required this.formData,
    required this.arrBarang,
  });

  @override
  State<TabFormBarang> createState() => _TabFormBarangState();
}

class _TabFormBarangState extends State<TabFormBarang> {
  late List<dynamic> data = [];
  late List<dynamic> arrPermintaan = [];
  late List<dynamic> permintaanOnprogressOption = [];

  Future<void> _getPermintaanOnprogressOption(pasgatId) async {
    await Provider.of<DistribusiPasgatProvider>(context, listen: false)
        .getDataListOption('/permintaan-barang-pasgat/on-progress',
            {'pasgat_id': pasgatId.toString()});
    // ignore: use_build_context_synchronously
    final result = Provider.of<DistribusiPasgatProvider>(context, listen: false)
        .dataListOption;
    setState(() {
      if (result.isNotEmpty) {
        permintaanOnprogressOption = result[0];
      } else {
        permintaanOnprogressOption = [];
      }
    });
  }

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
        return FormBarang(
          formData: widget.formData,
        );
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
        return FormBarang(formData: widget.formData, editBarang: editBarang);
      },
    ).then((value) => value != null
        ? setState(() {
            widget.arrBarang[index] = value;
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
                widget.arrBarang.removeAt(index);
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

    _getPermintaanOnprogressOption(widget.formData['pasgat_id']);
  }

  @override
  Widget build(BuildContext context) {
    final List<dynamic> data = widget.arrBarang;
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
                  onTap: () => _editBarang(index),
                  child: Card(
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          GestureDetector(
                              onTap: () => _editBarang(index),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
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
                                        'Gd. Sumber',
                                      ),
                                      Text(data[index]['nama_gudang_sumber'] ??
                                          ''),
                                    ],
                                  ),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text(
                                        'Gd. Tujuan',
                                      ),
                                      Text(data[index]['nama_gudang_tujuan'] ??
                                          ''),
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
                              )),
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

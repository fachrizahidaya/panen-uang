import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/button/custom_floating_action_button.dart';
import 'package:panen_uang_app/components/form/form_dropdown.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/models/distribusi-pasgat/distribusi_pasgat_provider.dart';
import 'package:panen_uang_app/screens/distribusi-pasgat/pengiriman_barang/form/form_barang.dart';
import 'package:panen_uang_app/screens/distribusi-pasgat/pengiriman_barang/form/form_barang_permintaan.dart';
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
  late List<dynamic> arrSelected = [];

  List<dynamic> get filteredRequestOptions {
    return permintaanOnprogressOption
        .where((item) => !arrSelected.contains(item['value'].toString()))
        .toList();
  }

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

  Future<void> _addPermintaanSelected(dynamic requestId) async {
    final id = int.tryParse(requestId);
    if (id != null && !arrSelected.contains(id)) {
      setState(() {
        arrSelected.add(id);
      });
    }
  }

  Future<void> _getPermintaanPending(permintaanId) async {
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
        return FormBarangPermintaan(
          permintaanId: permintaanId.toString(),
          arrPermintaan: arrPermintaan,
          onHandleChangeInput: _addPermintaanSelected,
        );
      },
    ).then((value) => value != null
        ? setState(() {
            widget.arrBarang.addAll(value);
          })
        : null);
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

  @override
  void initState() {
    super.initState();
    _getPermintaanOnprogressOption(widget.formData['pasgat_id']);
  }

  @override
  Widget build(BuildContext context) {
    final List<dynamic> data = widget.arrBarang;
    return Scaffold(
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: CustomTheme().padding('md'),
            child: FormDropdown(
              label: 'Barang dari permintaan',
              options: filteredRequestOptions,
              onChange: (value) {
                _getPermintaanPending(value);
              },
              selectedValue: null,
              req: true,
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
                        onTap: () => _editBarang(index),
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
                                      'Qty Kirim',
                                    ),
                                    Text(
                                      '${data[index]['qty_kirim']} Pcs',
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

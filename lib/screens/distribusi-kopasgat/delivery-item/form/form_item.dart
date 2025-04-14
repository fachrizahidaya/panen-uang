import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/dataview/view_text.dart';
import 'package:panen_uang_app/components/form/form_dropdown.dart';
import 'package:panen_uang_app/components/form/form_input_number.dart';
import 'package:panen_uang_app/components/form/form_select.dart';
import 'package:panen_uang_app/components/form/select_dialog.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/models/master-data/kopasgat.dart';
import 'package:panen_uang_app/models/persediaan/item.dart';
import 'package:panen_uang_app/models/persediaan/warehouse.dart';
import 'package:provider/provider.dart';

class FormItem extends StatefulWidget {
  // ignore: prefer_typing_uninitialized_variables
  final formData;
  // ignore: prefer_typing_uninitialized_variables
  final editBarang;
  const FormItem({super.key, this.formData, this.editBarang});

  @override
  State<FormItem> createState() => _FormItemState();
}

class _FormItemState extends State<FormItem> {
  final GlobalKey<FormState> _formBarangKey = GlobalKey();

  final ItemService _itemService = ItemService();
  final WarehouseService _gudangSumberService = WarehouseService();
  final TextEditingController _qtyController = TextEditingController();
  final TextEditingController _qtyKirimController = TextEditingController();

  late List<dynamic> itemOption = [];
  late List<dynamic> dataViewItem = [];
  late List<dynamic> unitOption = [];
  late List<dynamic> warehouseOption = [];
  late List<dynamic> warehouseToOption = [];
  late List<dynamic> warehouseFromOption = [];
  late List<dynamic> gudangTujuanOption = [];
  late int stokTersedia = 0;

  Map<String, dynamic> itemData = {
    'nama_referensi': null,
    'no_referensi': null,
    'referensi_id': null,
    'referensi_detail_id': null,
    'barang_id': null,
    'no_pesanan': null,
    'alamat_pengiriman': '',
    'sku': '',
    'nama_barang': '',
    'satuan_id': null,
    'nama_satuan': '',
    'qty_permintaan': 0,
    'qty_kirim': 0,
    'gudang_sumber_id': null,
    'nama_gudang_sumber': '',
    'gudang_tujuan_id': null,
    'nama_gudang_tujuan': '',
    'satuan_barang': [],
  };

  Future<void> _fetchItemOption() async {
    try {
      await _itemService.fetchOption(isInitialLoad: true);
      setState(() {
        itemOption = _itemService.listOption;
      });
    } catch (e) {
      throw Exception("Error fetching barang option: $e");
    }
  }

  Future<void> _getGudangSumberOption() async {
    try {
      await _gudangSumberService.fetchOptionPusat(isInitialLoad: true);
      setState(() {
        warehouseFromOption = _gudangSumberService.listOptionPusat;
        itemData['gudang_sumber_id'] =
            _gudangSumberService.listOptionPusat[0]['value'];
        itemData['nama_gudang_sumber'] =
            _gudangSumberService.listOptionPusat[0]['label'];
      });
    } catch (e) {
      throw Exception("Error get gudang sumber option: $e");
    }
  }

  Future<void> _getGudangTujuanOption() async {
    try {
      await Provider.of<KopasgatService>(context, listen: false)
          .getDataGudangKopasgat(widget.formData['kopasgat_id']);

      final List<dynamic> tempGudangTujuan =
          // ignore: use_build_context_synchronously
          Provider.of<KopasgatService>(context, listen: false)
              .dataGudangOptionKopasgat;

      setState(() {
        gudangTujuanOption = tempGudangTujuan;
        itemData['gudang_tujuan_id'] = tempGudangTujuan[0]['value'];
        itemData['nama_gudang_tujuan'] = tempGudangTujuan[0]['label'];
      });
    } catch (e) {
      throw Exception("Error get gudang tujuan option: $e");
    }
  }

  Future<void> _fetchFilterItem(itemId) async {
    try {
      await _itemService.fetchFilter(itemId);

      List<dynamic> tempUnitItem = [];
      for (var value in _itemService.dataView[0]['satuan_barang']) {
        tempUnitItem.add(
            {'label': value['satuan']['nama'], 'value': value['satuan_id']});
      }

      setState(() {
        unitOption.clear();
        dataViewItem = _itemService.dataView;
        unitOption.addAll(tempUnitItem);
      });
    } catch (e) {
      throw Exception("Error fetching barang option: $e");
    }
  }

  Future<void> _fetchStokGudangOption() async {
    try {
      await _itemService.fetchStokGudang(
          itemData['barang_id'], itemData['gudang_sumber_id']);
      setState(() {
        stokTersedia = 0;
        stokTersedia = _itemService.dataStokGudang[0]['total_stok'];
      });
    } catch (e) {
      throw Exception("Error fetching stok gudang: $e");
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchItemOption();
    _getGudangTujuanOption();
    _getGudangSumberOption();
    _fetchStokGudangOption();

    if (widget.editBarang != null) {
      setState(() {
        itemData = widget.editBarang;
        _fetchFilterItem(itemData['barang_id'].toString());
        _qtyController.text = itemData['qty'].toString();
      });
    }
  }

  @override
  void dispose() {
    // Dispose of the controller to free up resources
    _qtyController.dispose();
    _qtyKirimController.dispose();
    super.dispose();
  }

  _selectItem() {
    showModalBottomSheet(
      context: context,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(16),
        ),
      ),
      backgroundColor: Colors.white,
      isScrollControlled: true,
      builder: (BuildContext context) {
        return SelectDialog(
            label: 'Barang',
            options: itemOption,
            selected: itemData['barang_id'].toString(),
            handleChangeValue: (e) {
              setState(() {
                itemData['barang_id'] = e['value'].toString();
                itemData['nama_barang'] = e['label'].toString();
                _fetchFilterItem(e['value'].toString());
              });
              _fetchStokGudangOption();
            });
      },
    );
  }

  // _selectSatuan() {
  //   showModalBottomSheet(
  //     context: context,
  //     useSafeArea: true,
  //     shape: const RoundedRectangleBorder(
  //       borderRadius: BorderRadius.vertical(
  //         top: Radius.circular(16),
  //       ),
  //     ),
  //     backgroundColor: Colors.white,
  //     isScrollControlled: true,
  //     builder: (BuildContext context) {
  //       return SelectDialog(
  //           label: 'Satuan',
  //           options: satuanBarangOption,
  //           selected: dataBarang['satuan_id'].toString(),
  //           handleChangeValue: (e) {
  //             setState(() {
  //               dataBarang['satuan_id'] = e['value'].toString();
  //               dataBarang['nama_satuan'] = e['label'].toString();
  //             });
  //           });
  //     },
  //   );
  // }

  _selectGudangSumber(warehouseId) {
    final filtered =
        warehouseFromOption.where((element) => element['value'] == warehouseId);
    setState(() {
      itemData['gudang_sumber_id'] = filtered.first['value'];
      itemData['nama_gudang_sumber'] = filtered.first['label'];
    });
  }

  _selectGudangTujuan(warehouseId) {
    final filtered =
        gudangTujuanOption.where((element) => element['value'] == warehouseId);
    setState(() {
      itemData['gudang_tujuan_id'] = filtered.first['value'];
      itemData['nama_gudang_tujuan'] = filtered.first['label'];
    });
  }

  Future<void> _submit() async {
    if (_formBarangKey.currentState!.validate()) {
      _formBarangKey.currentState?.save();
      Navigator.pop(context, itemData);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: CustomTheme().containerBottomSheetDecoration(),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomTheme().horizontalLineBottomSheet(),
            Padding(
              padding: const EdgeInsets.only(
                left: 16.0,
                right: 16,
                bottom: 16,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Barang',
                      style: TextStyle(
                        fontSize: CustomTheme().fontSize('xl'),
                        fontWeight: CustomTheme().fontWeight('bold'),
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: _submit,
                    child: Text(
                      'Simpan',
                      style: TextStyle(
                        color: CustomTheme().colors('base'),
                        fontSize: CustomTheme().fontSize('md'),
                        fontWeight: CustomTheme().fontWeight('bold'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Form(
              key: _formBarangKey,
              child: Container(
                padding:
                    const EdgeInsets.only(left: 16, right: 16, bottom: 16.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    itemData['referensi_id'] != null
                        ? Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ViewText(
                                viewLabel: 'No. Permintaan',
                                viewValue: itemData['no_referensi'].toString(),
                              ),
                              CustomTheme().vGap('xl'),
                              ViewText(
                                viewLabel: 'Barang',
                                viewValue: itemData['nama_barang'].toString(),
                              ),
                              CustomTheme().vGap('xl'),
                              // ViewText(
                              //   viewLabel: 'Gudang Sumber',
                              //   viewValue:
                              //       itemData['nama_gudang_sumber'].toString(),
                              // ),
                              FormDropdown(
                                label: 'Gudang Sumber',
                                options: warehouseFromOption,
                                onChange: (value) {
                                  _selectGudangSumber(value);
                                  _fetchStokGudangOption();
                                },
                                selectedValue: null
                                // itemData['gudang_sumber_id']
                                ,
                                req: true,
                              ),
                              CustomTheme().vGap('xl'),
                              ViewText(
                                  viewLabel: 'Stok Tersedia',
                                  viewValue: stokTersedia.toString()),
                              CustomTheme().vGap('xl'),
                              ViewText(
                                viewLabel: 'Satuan',
                                viewValue: itemData['nama_satuan'].toString(),
                              ),
                            ],
                          )
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              FormSelect(
                                label: 'Barang',
                                onTap: () => _selectItem(),
                                selectedLabel: itemData['nama_barang'],
                                selectedValue: itemData['barang_id'].toString(),
                                required: true,
                              ),
                              CustomTheme().vGap('xl'),
                              FormDropdown(
                                label: 'Gudang Sumber',
                                options: warehouseFromOption,
                                onChange: (value) {
                                  _selectGudangSumber(value);
                                },
                                selectedValue: itemData['gudang_sumber_id'],
                                req: true,
                              ),
                              CustomTheme().vGap('xl'),
                              ViewText(
                                viewLabel: 'Stok Tersedia',
                                viewValue: stokTersedia.toString(),
                              ),
                              CustomTheme().vGap('xl'),
                              FormDropdown(
                                label: 'Satuan',
                                options: unitOption,
                                onChange: (value) {
                                  setState(() {
                                    itemData['satuan_id'] = value;
                                  });
                                },
                                selectedValue: itemData['satuan_id'],
                                req: true,
                              ),
                            ],
                          ),
                    CustomTheme().vGap('xl'),
                    FormInputNumber(
                      formController: _qtyKirimController,
                      label: 'Qty Kirim',
                      required: true,
                      fieldName: 'qty_kirim',
                      onChange: (value) => {
                        setState(
                          () {
                            if (value <= stokTersedia) {
                              itemData['qty_kirim'] = value;
                              _qtyKirimController.text = value.toString();
                            } else {
                              _qtyKirimController.text =
                                  itemData['qty_kirim'].toString();
                            }
                          },
                        ),
                      },
                    ),
                    CustomTheme().vGap('xl'),
                    FormDropdown(
                      label: 'Gudang Tujuan',
                      options: gudangTujuanOption,
                      onChange: (value) {
                        _selectGudangTujuan(value);
                      },
                      selectedValue: itemData['gudang_tujuan_id'],
                      req: true,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

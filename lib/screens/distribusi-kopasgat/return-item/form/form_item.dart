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
  final WarehouseService _gudangTujuanService = WarehouseService();
  final TextEditingController _qtyController = TextEditingController();

  late List<dynamic> itemOption = [];
  late List<dynamic> dataViewItem = [];
  late List<dynamic> unitOption = [];
  late List<dynamic> warehouseOption = [];
  late List<dynamic> gudangSumberOption = [];
  late List<dynamic> gudangTujuanOption = [];
  late int stokTersedia = 0;

  Map<String, dynamic> itemData = {
    'barang_id': null,
    'nama_barang': '',
    'qty': '',
    'satuan_id': null,
    'nama_satuan': '',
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
      await Provider.of<KopasgatService>(context, listen: false)
          .getDataGudangKopasgat(widget.formData['kopasgat_id']);

      final List<dynamic> tempGudangSumber =
          // ignore: use_build_context_synchronously
          Provider.of<KopasgatService>(context, listen: false)
              .dataGudangOptionKopasgat;

      setState(() {
        gudangSumberOption = tempGudangSumber;
        itemData['gudang_sumber_id'] = tempGudangSumber[0]['value'];
        itemData['nama_gudang_sumber'] = tempGudangSumber[0]['label'];
      });
    } catch (e) {
      throw Exception("Error get gudang sumber option: $e");
    }
  }

  Future<void> _getGudangTujuanOption() async {
    try {
      await _gudangTujuanService.fetchOptionPusat(isInitialLoad: true);
      setState(() {
        gudangTujuanOption = _gudangTujuanService.listOptionPusat;
        itemData['gudang_tujuan_id'] =
            _gudangTujuanService.listOption[0]['value'];
        itemData['nama_gudang_tujuan'] =
            _gudangTujuanService.listOption[0]['label'];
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
        unitOption = tempUnitItem;
      });
    } catch (e) {
      throw Exception("Error fetching barang option: $e");
    }
  }

  Future<void> _fetchStokGudangOption() async {
    try {
      await _itemService.fetchStokGudang(itemData['barang_id'].toString(),
          itemData['gudang_sumber_id'].toString());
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
    _getGudangSumberOption();
    _getGudangTujuanOption();

    if (widget.editBarang != null) {
      setState(() {
        itemData = widget.editBarang;
        _fetchFilterItem(itemData['barang_id'].toString());
        _qtyController.text = itemData['qty'].toString();
        _fetchStokGudangOption();
      });
    }
  }

  Future<void> _initializeForm() async {
    await _fetchItemOption();
    await _getGudangSumberOption();
    await _getGudangTujuanOption();

    if (widget.editBarang != null) {
      itemData = widget.editBarang;
      _qtyController.text = itemData['qty'].toString();

      // Wait for filter data and stock
      await _fetchFilterItem(itemData['barang_id'].toString());
      await _fetchStokGudangOption();

      // Now safely update UI
      setState(() {});
    } else {
      _fetchStokGudangOption();
    }
  }

  @override
  void dispose() {
    // Dispose of the controller to free up resources
    _qtyController.dispose();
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

  _selectGudangSumber(gudangId) {
    final filtered =
        gudangSumberOption.where((element) => element['value'] == gudangId);
    setState(() {
      itemData['gudang_sumber_id'] = filtered.first['value'];
      itemData['nama_gudang_sumber'] = filtered.first['label'];
    });
  }

  _selectGudangTujuan(gudangId) {
    final filtered =
        gudangTujuanOption.where((element) => element['value'] == gudangId);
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
                      options: gudangSumberOption,
                      onChange: (value) {
                        _selectGudangSumber(value);
                        _fetchStokGudangOption();
                      },
                      selectedValue: itemData['gudang_sumber_id'],
                      req: true,
                    ),
                    CustomTheme().vGap('xl'),
                    ViewText(
                        viewLabel: 'Stok Tersedia',
                        viewValue: stokTersedia.toString()),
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
                    CustomTheme().vGap('xl'),
                    FormInputNumber(
                      formController: _qtyController,
                      label: 'Qty',
                      required: true,
                      fieldName: 'qty',
                      onChange: (value) => {
                        setState(
                          () {
                            if (value <= stokTersedia) {
                              itemData['qty'] = value;

                              _qtyController.text = value.toString();
                            } else {
                              _qtyController.text = itemData['qty'].toString();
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

import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/dataview/view_text.dart';
import 'package:panen_uang_app/components/form/form_dropdown.dart';
import 'package:panen_uang_app/components/form/form_input_number.dart';
import 'package:panen_uang_app/components/form/form_select.dart';
import 'package:panen_uang_app/components/form/select_dialog.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/helpers/helper.dart';
import 'package:panen_uang_app/models/master-data/kopasgat.dart';
import 'package:panen_uang_app/models/persediaan/item.dart';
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
  final TextEditingController _hargaSatuanController = TextEditingController();
  final TextEditingController _qtyController = TextEditingController();

  late List<dynamic> itemOption = [];
  late List<dynamic> dataViewItem = [];
  late List<dynamic> unitOption = [];
  late List<dynamic> warehouseOption = [];
  late int stokTersedia = 0;

  Map<String, dynamic> itemData = {
    'barang_id': null,
    'nama_barang': '',
    'qty': 0,
    'qty_kirim': 0,
    'qty_pesanan': 0,
    'qty_terima': 0,
    'satuan_id': null,
    'nama_satuan': '',
    'gudang_id': null,
    'nama_gudang': '',
  };

  Future<void> _getGudangTujuanOption() async {
    try {
      await Provider.of<KopasgatService>(context, listen: false)
          .getDataGudangKopasgat(widget.formData['kopasgat_id']);

      final List<dynamic> tempGudang =
          // ignore: use_build_context_synchronously
          Provider.of<KopasgatService>(context, listen: false)
              .dataGudangOptionKopasgat;

      setState(() {
        warehouseOption = tempGudang;
        widget.editBarang['gudang_id'] = tempGudang[0]['value'];
        widget.editBarang['nama_gudang'] = tempGudang[0]['label'];
      });
    } catch (e) {
      throw Exception("Error get gudang option: $e");
    }
  }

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

  Future<void> _fetchFilterItem(itemId) async {
    try {
      await _itemService.fetchFilter(itemId);

      List<dynamic> tempUnitItem = [];
      for (var value in _itemService.dataView[0]['satuan_barang']) {
        tempUnitItem.add(
            {'label': value['satuan']['nama'], 'value': value['satuan_id']});
      }
      setState(() {
        dataViewItem = _itemService.dataView;
        unitOption = tempUnitItem;
        itemData['harga_satuan'] =
            _itemService.dataView[0]['satuan_barang'][0]['harga_satuan'];
        _hargaSatuanController.text = Helper()
            .numberFormat(
                _itemService.dataView[0]['satuan_barang'][0]['harga_satuan'])
            .toString();
      });
    } catch (e) {
      throw Exception("Error fetching barang option: $e");
    }
  }

  Future<void> _fetchStokGudangOption() async {
    try {
      setState(() {
        stokTersedia = 0;
      });
      await _itemService.fetchStokGudang(
          itemData['barang_id'].toString(), itemData['gudang_id'].toString());
      setState(() {
        stokTersedia = _itemService.dataStokGudang[0]['total_stok'];
      });
    } catch (e) {
      throw Exception("Error fetching stok gudang: $e");
    }
  }

  @override
  void initState() {
    super.initState();
    _getGudangTujuanOption();

    if (widget.editBarang != null) {
      setState(() {
        _qtyController.text = widget.editBarang['qty_terima'].toString();
      });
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
                // itemData['barang']['id'] = e['value'].toString();
                // itemData['barang']['nama'] = e['label'].toString();
                _fetchFilterItem(e['value'].toString());
              });
              _fetchStokGudangOption();
            });
      },
    );
  }

  _selectGudang(gudangId) {
    final filtered =
        warehouseOption.where((element) => element['value'] == gudangId);
    setState(() {
      widget.editBarang['gudang_id'] = filtered.first['value'];
      widget.editBarang['nama_gudang'] = filtered.first['label'];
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
                    ViewText(
                      viewLabel: 'Barang',
                      viewValue: widget.editBarang['nama_barang'],
                    ),
                    CustomTheme().vGap('xl'),
                    ViewText(
                      viewLabel: 'Satuan',
                      viewValue: widget.editBarang['nama_satuan'],
                    ),
                    CustomTheme().vGap('xl'),
                    FormInputNumber(
                      formController: _qtyController,
                      label: 'Qty Terima',
                      required: true,
                      fieldName: 'qty_terima',
                      onChange: (value) => {
                        setState(
                          () {
                            if (value <= widget.editBarang['qty_kirim']) {
                              itemData['qty_terima'] = value;

                              _qtyController.text = value.toString();
                            } else {
                              _qtyController.text =
                                  itemData['qty_terima'].toString();
                            }
                          },
                        ),
                      },
                    ),
                    CustomTheme().vGap('xl'),
                    FormDropdown(
                      label: 'Gudang',
                      options: warehouseOption,
                      onChange: (value) {
                        _selectGudang(value);
                      },
                      selectedValue: itemData['gudang_id'],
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

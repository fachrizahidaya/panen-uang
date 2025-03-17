import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/form/form_dropdown.dart';
import 'package:panen_uang_app/components/form/form_input_number.dart';
import 'package:panen_uang_app/components/form/form_select.dart';
import 'package:panen_uang_app/components/form/select_dialog.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/models/persediaan/item.dart';
import 'package:panen_uang_app/models/persediaan/warehouse.dart';

class FormBarang extends StatefulWidget {
  // ignore: prefer_typing_uninitialized_variables
  final editBarang;
  const FormBarang({super.key, this.editBarang});

  @override
  State<FormBarang> createState() => _FormBarangState();
}

class _FormBarangState extends State<FormBarang> {
  final GlobalKey<FormState> _formBarangKey = GlobalKey();

  final ItemService _itemService = ItemService();
  final WarehouseService _gudangService = WarehouseService();
  final TextEditingController _qtyController = TextEditingController();

  late List<dynamic> barangOption = [];
  late List<dynamic> dataViewBarang = [];
  late List<dynamic> satuanBarangOption = [];
  late List<dynamic> gudangOption = [];

  Map<String, dynamic> dataBarang = {
    'barang': {'id': '', 'nama': ''},
    'barang_id': '',
    'nama_barang': '',
    'qty': '',
    'satuan_id': null,
    'nama_satuan': '',
    'gudang_id': null,
    'nama_gudang': '',
  };

  Future<void> _fetchBarangOption() async {
    try {
      await _itemService.fetchOption(isInitialLoad: true);
      setState(() {
        barangOption = _itemService.listOption;
      });
    } catch (e) {
      throw Exception("Error fetching barang option: $e");
    }
  }

  Future<void> _fetchGudangOption() async {
    try {
      await _gudangService.fetchOption(isInitialLoad: true);
      setState(() {
        gudangOption = _gudangService.listOption;
        dataBarang['gudang_id'] = _gudangService.listOption[0]['value'];
        dataBarang['nama_gudang'] = _gudangService.listOption[0]['label'];
      });
    } catch (e) {
      throw Exception("Error fetching gudang option: $e");
    }
  }

  Future<void> _fetchFilterBarang(barangId) async {
    try {
      await _itemService.fetchFilter(barangId);

      List<dynamic> tempSatuanBarang = [];
      for (var value in _itemService.dataView[0]['satuan_barang']) {
        tempSatuanBarang.add(
            {'label': value['satuan']['nama'], 'value': value['satuan_id']});
      }

      setState(() {
        satuanBarangOption.clear();
        dataViewBarang = _itemService.dataView;
        satuanBarangOption.addAll(tempSatuanBarang);
      });
    } catch (e) {
      throw Exception("Error fetching barang option: $e");
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchBarangOption();
    _fetchGudangOption();

    if (widget.editBarang != null) {
      setState(() {
        dataBarang = widget.editBarang;
        _fetchFilterBarang(dataBarang['barang_id'].toString());
        _qtyController.text = dataBarang['qty'].toString();
      });
    }
  }

  _selectBarang() {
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
            options: barangOption,
            selected: dataBarang['barang_id'].toString(),
            handleChangeValue: (e) {
              setState(() {
                dataBarang['barang_id'] = e['value'].toString();
                dataBarang['nama_barang'] = e['label'].toString();
                dataBarang['barang']['id'] = e['value'].toString();
                dataBarang['barang']['nama'] = e['label'].toString();
                _fetchFilterBarang(e['value'].toString());
              });
            });
      },
    );
  }

  _selectGudang(gudangId) {
    final filtered =
        gudangOption.where((element) => element['value'] == gudangId);
    setState(() {
      dataBarang['gudang_id'] = filtered.first['value'];
      dataBarang['nama_gudang'] = filtered.first['label'];
    });
  }

  Future<void> _submit() async {
    if (_formBarangKey.currentState!.validate()) {
      _formBarangKey.currentState?.save();
      Navigator.pop(context, dataBarang);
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
                      'Tambah Barang',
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
                      onTap: () => _selectBarang(),
                      selectedLabel: dataBarang['nama_barang'],
                      selectedValue: dataBarang['barang_id'],
                      required: true,
                    ),
                    CustomTheme().vGap('xl'),
                    FormDropdown(
                      label: 'Satuan',
                      options: satuanBarangOption,
                      onChange: (value) {
                        setState(() {
                          dataBarang['satuan_id'] = value;
                        });
                      },
                      selectedValue: dataBarang['satuan_id'],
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
                            dataBarang['qty'] = value;
                            _qtyController.text = value.toString();
                          },
                        ),
                      },
                    ),
                    CustomTheme().vGap('xl'),
                    FormDropdown(
                      label: 'Gudang',
                      options: gudangOption,
                      onChange: (value) {
                        _selectGudang(value);
                      },
                      selectedValue: dataBarang['gudang_id'],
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

import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/form/form_input_number.dart';
import 'package:panen_uang_app/components/form/form_select.dart';
import 'package:panen_uang_app/components/form/select_dialog.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/models/persediaan/item.dart';
import 'package:panen_uang_app/models/persediaan/warehouse.dart';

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
  final WarehouseService _gudangService = WarehouseService();
  final TextEditingController _qtyController = TextEditingController();

  late List<dynamic> barangOption = [];
  late List<dynamic> dataViewBarang = [];
  late List<dynamic> satuanBarangOption = [];
  late List<dynamic> gudangOption = [];
  late int stokTersedia = 0;

  Map<String, dynamic> dataBarang = {
    'barang': {'id': null, 'nama': ''},
    'barang_id': null,
    'pesanan_pembelian_id': null,
    'pesanan_pembelian_barang_id': null,
    'pesanan_pembelian': '',
    'nama_barang': '',
    'qty_pesanan': 0,
    'qty_terima': 0,
    'satuan': {'id': null, 'nama': ''},
    'satuan_id': null,
    'nama_satuan': '',
    'gudang': {'id': null, 'nama': ''},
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
      await _gudangService.getDataOption();
      setState(() {
        gudangOption = _gudangService.dataListOption;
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
        dataViewBarang = _itemService.dataView;
        satuanBarangOption = tempSatuanBarang;
      });
    } catch (e) {
      throw Exception("Error fetching barang option: $e");
    }
  }

  @override
  void initState() {
    super.initState();
    _initializeForm();

    if (widget.editBarang != null) {
      setState(() {
        dataBarang = widget.editBarang;
        _fetchFilterBarang(dataBarang['barang_id'].toString());
        _qtyController.text = dataBarang['qty_terima'].toString();
      });
    }
  }

  Future<void> _initializeForm() async {
    await _fetchBarangOption();
    await _fetchGudangOption();

    if (widget.editBarang != null) {
      dataBarang = widget.editBarang;
      _qtyController.text = dataBarang['qty_terima'].toString();
      await _fetchFilterBarang(dataBarang['barang_id'].toString());
      setState(() {});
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

  _selectSatuan() {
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
            label: 'Satuan',
            options: satuanBarangOption,
            selected: dataBarang['satuan_id'].toString(),
            handleChangeValue: (e) {
              setState(() {
                dataBarang['satuan_id'] = e['value'].toString();
                dataBarang['nama_satuan'] = e['label'].toString();
                dataBarang['satuan']['id'] = e['value'].toString();
                dataBarang['satuan']['nama'] = e['label'].toString();
              });
            });
      },
    );
  }

  _selectGudang() {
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
            label: 'Gudang',
            options: gudangOption,
            selected: dataBarang['gudang_id'].toString(),
            handleChangeValue: (e) {
              setState(() {
                dataBarang['gudang_id'] = e['value'].toString();
                dataBarang['nama_gudang'] = e['label'].toString();
                dataBarang['gudang']['id'] = e['value'].toString();
                dataBarang['gudang']['nama'] = e['label'].toString();
              });
            });
      },
    );
  }

  Future<void> _submit() async {
    if (_formBarangKey.currentState!.validate()) {
      _formBarangKey.currentState?.save();
      dataBarang['qty_terima'] = int.tryParse(_qtyController.text) ?? 0;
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
                    dataBarang['pesanan_pembelian_id'] != null
                        ? Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              FormSelect(
                                label: 'Barang',
                                onTap: () => _selectBarang(),
                                selectedLabel:
                                    dataBarang['nama_barang'].toString(),
                                selectedValue:
                                    dataBarang['barang_id'].toString(),
                                required: true,
                              ),
                              CustomTheme().vGap('xl'),
                              FormSelect(
                                label: 'Satuan',
                                onTap: () => _selectSatuan(),
                                selectedLabel:
                                    dataBarang['nama_satuan'].toString(),
                                selectedValue:
                                    dataBarang['satuan_id'].toString(),
                                required: true,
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
                                      if (value <=
                                          widget.editBarang['qty_pesanan']) {
                                        dataBarang['qty_terima'] = value;

                                        _qtyController.text = value.toString();
                                      } else {
                                        _qtyController.text =
                                            dataBarang['qty_terima'].toString();
                                      }
                                    },
                                  ),
                                },
                              ),
                              CustomTheme().vGap('xl'),
                              FormSelect(
                                label: 'Gudang',
                                onTap: () => _selectGudang(),
                                selectedLabel:
                                    dataBarang['nama_gudang'].toString(),
                                selectedValue:
                                    dataBarang['gudang_id'].toString(),
                                required: true,
                              ),
                            ],
                          )
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              FormSelect(
                                label: 'Barang',
                                onTap: () => _selectBarang(),
                                selectedLabel:
                                    dataBarang['nama_barang'].toString(),
                                selectedValue:
                                    dataBarang['barang_id'].toString(),
                                required: true,
                              ),
                              CustomTheme().vGap('xl'),
                              FormSelect(
                                label: 'Satuan',
                                onTap: () => _selectSatuan(),
                                selectedLabel:
                                    dataBarang['nama_satuan'].toString(),
                                selectedValue:
                                    dataBarang['satuan_id'].toString(),
                                required: true,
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
                                      _qtyController.text = value.toString();
                                      dataBarang['qty_terima'] = value;
                                      dataBarang['qty_pesanan'] = value;
                                    },
                                  ),
                                },
                              ),
                              CustomTheme().vGap('xl'),
                              FormSelect(
                                label: 'Gudang',
                                onTap: () => _selectGudang(),
                                selectedLabel:
                                    dataBarang['nama_gudang'].toString(),
                                selectedValue:
                                    dataBarang['gudang_id'].toString(),
                                required: true,
                              ),
                            ],
                          )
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

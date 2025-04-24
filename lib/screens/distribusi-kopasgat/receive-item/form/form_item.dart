import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/dataview/view_text.dart';
import 'package:panen_uang_app/components/form/form_dropdown.dart';
import 'package:panen_uang_app/components/form/form_input_number.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/models/master-data/kopasgat.dart';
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

  final TextEditingController _qtyController = TextEditingController();

  late List<dynamic> itemOption = [];
  late List<dynamic> dataViewItem = [];
  late List<dynamic> unitOption = [];
  late List<dynamic> warehouseOption = [];
  late int stokTersedia = 0;

  Map<String, dynamic> itemData = {
    'nama_pengiriman': null,
    'no_pengiriman': null,
    'pengiriman_barang_kopasgat_id': null,
    'pengiriman_barang_kopasgat_detail_id': null,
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

  @override
  void initState() {
    super.initState();
    _initializeForm();

    if (widget.editBarang != null) {
      setState(() {
        _qtyController.text = widget.editBarang['qty_terima'].toString();
      });
    }
  }

  Future<void> _initializeForm() async {
    await _getGudangTujuanOption();

    if (widget.editBarang != null) {
      itemData = widget.editBarang;
      _qtyController.text = itemData['qty_terima'].toString();
      setState(() {});
    }
  }

  @override
  void dispose() {
    // Dispose of the controller to free up resources
    _qtyController.dispose();
    super.dispose();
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
                    itemData['referensi_id'] != null
                        ? Column(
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
                                      if (value <=
                                          widget.editBarang['qty_kirim']) {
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
                              )
                            ],
                          )
                        : ViewText(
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

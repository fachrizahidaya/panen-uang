import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/dataview/view_text.dart';
import 'package:panen_uang_app/components/form/form_dropdown.dart';
import 'package:panen_uang_app/components/form/form_input_number.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/models/master-data/pasgat.dart';
import 'package:provider/provider.dart';

class FormBarang extends StatefulWidget {
  // ignore: prefer_typing_uninitialized_variables
  final formData;
  // ignore: prefer_typing_uninitialized_variables
  final editBarang;
  const FormBarang({super.key, this.formData, this.editBarang});

  @override
  State<FormBarang> createState() => _FormBarangState();
}

class _FormBarangState extends State<FormBarang> {
  final GlobalKey<FormState> _formBarangKey = GlobalKey();
  final TextEditingController _qtyTerimaController = TextEditingController();

  late List<dynamic> gudangOption = [];

  Future<void> _getGudangTujuanOption() async {
    try {
      await Provider.of<PasgatService>(context, listen: false)
          .getDataGudang(widget.formData['pasgat_id']);

      final List<dynamic> tempGudang =
          // ignore: use_build_context_synchronously
          Provider.of<PasgatService>(context, listen: false).dataGudangOption;

      setState(() {
        gudangOption = tempGudang;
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
    _getGudangTujuanOption();

    if (widget.editBarang != null) {
      setState(() {
        _qtyTerimaController.text = widget.editBarang['qty_terima'].toString();
      });
    }
  }

  @override
  void dispose() {
    // Dispose of the controller to free up resources
    _qtyTerimaController.dispose();
    super.dispose();
  }

  _selectGudang(gudangId) {
    final filtered =
        gudangOption.where((element) => element['value'] == gudangId);
    setState(() {
      widget.editBarang['gudang_id'] = filtered.first['value'];
      widget.editBarang['nama_gudang'] = filtered.first['label'];
    });
  }

  Future<void> _submit() async {
    if (_formBarangKey.currentState!.validate()) {
      _formBarangKey.currentState?.save();

      Navigator.pop(context, widget.editBarang);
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
                      formController: _qtyTerimaController,
                      label: 'Qty Terima',
                      required: true,
                      fieldName: 'qty_terima',
                      onChange: (value) => {
                        setState(
                          () {
                            if (value <= widget.editBarang['qty_kirim']) {
                              widget.editBarang['qty_terima'] = value;
                              _qtyTerimaController.text = value.toString();
                            } else {
                              _qtyTerimaController.text =
                                  widget.editBarang['qty_terima'].toString();
                            }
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
                      selectedValue: widget.editBarang['gudang_id'],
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

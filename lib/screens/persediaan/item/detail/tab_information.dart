import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/dataview/view_text.dart';
import 'package:panen_uang_app/components/form/form_input_text.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/models/persediaan/unit.dart';

class TabInformation extends StatefulWidget {
  // ignore: prefer_typing_uninitialized_variables
  final data;
  final onHandleChangeInput;

  const TabInformation({super.key, this.data, this.onHandleChangeInput});

  @override
  State<TabInformation> createState() => _TabInformationState();
}

class _TabInformationState extends State<TabInformation> {
  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _kategoriController = TextEditingController();
  final TextEditingController _skuController = TextEditingController();
  final TextEditingController _barcodeController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _namaController.text = widget.data[0]['nama'].toString();
    _kategoriController.text =
        widget.data[0]['kategori_barang']['nama'].toString();
    _skuController.text = widget.data[0]['sku'].toString();
    _barcodeController.text = widget.data[0]['barcode'].toString();
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Card(
        child: Container(
          padding: const EdgeInsets.all(12),
          child: data.isNotEmpty
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                      // ViewText(
                      //   viewLabel: 'Nama',
                      //   viewValue: data[0]['nama'].toString(),
                      // ),
                      FormInputText(
                          label: 'Nama',
                          fieldName: '',
                          formController: _namaController,
                          onChange: (value) {
                            widget.onHandleChangeInput('nama', value);
                          }),
                      CustomTheme().vGap('xl'),
                      // ViewText(
                      //   viewLabel: 'Kategori',
                      //   viewValue:
                      //       data[0]['kategori_barang']['nama'].toString(),
                      // ),
                      FormInputText(
                          label: 'Kategori',
                          fieldName: '',
                          formController: _kategoriController,
                          onChange: (value) {
                            widget.onHandleChangeInput(
                                'kategori_barang', value);
                          }),
                      CustomTheme().vGap('xl'),
                      // ViewText(
                      //   viewLabel: 'SKU',
                      //   viewValue: '${data[0]['sku']}',
                      // ),
                      FormInputText(
                          label: 'SKU',
                          fieldName: '',
                          formController: _skuController,
                          onChange: (value) {
                            widget.onHandleChangeInput('sku', value);
                          }),
                      CustomTheme().vGap('xl'),
                      // ViewText(
                      //   viewLabel: 'Barcode',
                      //   viewValue: '${data[0]['barcode']}',
                      // ),
                      FormInputText(
                          label: 'Barcode',
                          fieldName: '',
                          formController: _barcodeController,
                          onChange: (value) {
                            widget.onHandleChangeInput('barcode', value);
                          }),
                    ])
              : Container(),
        ),
      ),
    );
  }
}

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/dataview/view_text.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/models/persediaan/category.dart';

class TabInformation extends StatefulWidget {
  // ignore: prefer_typing_uninitialized_variables
  final data;
  // ignore: prefer_typing_uninitialized_variables
  final onHandleChangeInput;

  const TabInformation({super.key, this.data, this.onHandleChangeInput});

  @override
  State<TabInformation> createState() => _TabInformationState();
}

class _TabInformationState extends State<TabInformation> {
  final CategoryService _categoryService = CategoryService();
  File? _selectedImage;

  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _kategoriController = TextEditingController();
  final TextEditingController _skuController = TextEditingController();
  final TextEditingController _barcodeController = TextEditingController();

  late List<dynamic> categoryOption = [];

  Future<void> _fetchCategoryOption() async {
    try {
      await _categoryService.fetchOption(isInitialLoad: true);
      setState(() {
        categoryOption = _categoryService.listOption;
      });
    } catch (e) {
      throw Exception("Error fetching category option: $e");
    }
  }

  // Future<void> _pickImage() async {
  //   final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
  //   if (pickedFile != null) {
  //     setState(() {
  //       _selectedImage = File(pickedFile.path);
  //     });
  //     widget.onHandleChangeInput('gambar', pickedFile.path);
  //   }
  // }

  @override
  void initState() {
    super.initState();
    _fetchCategoryOption();
    _namaController.text = widget.data[0]['nama'].toString();
    _kategoriController.text =
        widget.data[0]['kategori_barang']['nama'].toString();
    _skuController.text = widget.data[0]['sku'].toString();
    _barcodeController.text = widget.data[0]['barcode'].toString();
    if (widget.data[0]['gambar'] != null) {
      _selectedImage = File(widget.data[0]['gambar']);
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;

    return Container(
        color: const Color(0xFFEBEBEB),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Card(
            child: Container(
              padding: const EdgeInsets.all(12),
              child: data.isNotEmpty
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                          ViewText(
                            viewLabel: 'Nama',
                            viewValue: data[0]['nama'].toString(),
                          ),
                          // FormInputText(
                          //     label: 'Nama',
                          //     fieldName: '',
                          //     formController: _namaController,
                          //     onChange: (value) {
                          //       widget.onHandleChangeInput('nama', value);
                          //     }),
                          CustomTheme().vGap('xl'),
                          ViewText(
                            viewLabel: 'Kategori',
                            viewValue:
                                data[0]['kategori_barang']['nama'].toString(),
                          ),
                          // FormInputText(
                          //     label: 'Kategori',
                          //     fieldName: '',
                          //     formController: _kategoriController,
                          //     onChange: (value) {
                          //       widget.onHandleChangeInput(
                          //           'kategori_barang', value);
                          //     }),
                          // FormDropdown(
                          //   label: 'Kategori',
                          //   options: categoryOption,
                          //   onChange: (value) {
                          //     setState(() {
                          //       widget.onHandleChangeInput(
                          //           'kategori_barang_id', value);
                          //     });
                          //   },
                          //   selectedValue: data[0]['kategori_barang_id'],
                          //   req: true,
                          // ),
                          CustomTheme().vGap('xl'),
                          ViewText(
                            viewLabel: 'SKU',
                            viewValue: '${data[0]['sku']}',
                          ),
                          // FormInputText(
                          //     label: 'SKU',
                          //     fieldName: '',
                          //     formController: _skuController,
                          //     onChange: (value) {
                          //       widget.onHandleChangeInput('sku', value);
                          //     }),
                          CustomTheme().vGap('xl'),
                          ViewText(
                            viewLabel: 'Barcode',
                            viewValue: '${data[0]['barcode']}',
                          ),
                          // FormInputText(
                          //     label: 'Barcode',
                          //     fieldName: '',
                          //     formController: _barcodeController,
                          //     onChange: (value) {
                          //       widget.onHandleChangeInput('barcode', value);
                          //     }),
                          CustomTheme().vGap('xl'),
                          _selectedImage != null
                              ? Image.file(
                                  _selectedImage!,
                                  width: 100,
                                  height: 100,
                                  fit: BoxFit.contain,
                                )
                              : const Text("No image"),
                          // TextButton(
                          //   onPressed: _pickImage,
                          //   child: const Text("Pilih gambar"),
                          // ),
                        ])
                  : Container(),
            ),
          ),
        ));
  }
}

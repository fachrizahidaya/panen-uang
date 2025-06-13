import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/form/form_dropdown.dart';
import 'package:panen_uang_app/components/form/form_group_text_multiline.dart';
import 'package:panen_uang_app/components/form/form_image.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/models/persediaan/category.dart';

class TabInformation extends StatefulWidget {
  // ignore: prefer_typing_uninitialized_variables
  final formData;
  // ignore: prefer_typing_uninitialized_variables
  final onHandleChangeInput;

  const TabInformation({super.key, this.formData, this.onHandleChangeInput});

  @override
  State<TabInformation> createState() => _TabInformationState();
}

class _TabInformationState extends State<TabInformation> {
  final CategoryService _categoryService = CategoryService();
  final TextEditingController _nameController = TextEditingController();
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

  @override
  void initState() {
    super.initState();
    _fetchCategoryOption();
    if (widget.formData['nama'] != null) {
      _nameController.text = widget.formData['nama'];
    }

    if (widget.formData['sku'] != null) {
      _skuController.text = widget.formData['sku'];
    }

    if (widget.formData['barcode'] != null) {
      _barcodeController.text = widget.formData['barcode'];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
        color: const Color(0xFFEBEBEB),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Card(
            child: Container(
              padding: CustomTheme().padding('card'),
              child: Column(
                children: [
                  FormDropdown(
                    label: 'Kategori',
                    options: categoryOption,
                    onChange: (value) {
                      setState(() {
                        widget.onHandleChangeInput('kategori_barang_id', value);
                      });
                    },
                    selectedValue: widget.formData['kategori_barang_id'],
                    req: true,
                  ),
                  CustomTheme().vGap('xl'),
                  // FormInputText(
                  //   formController: _nameController,
                  //   label: 'Nama',
                  //   fieldName: widget.formData['nama'],
                  //   req: true,
                  //   onChange: (value) {
                  //     setState(() {
                  //       _nameController.text = value.toString();
                  //       widget.onHandleChangeInput('nama', value);
                  //     });
                  //   },
                  // ),
                  FormGroupTextMultiline(
                    label: 'Nama',
                    formControl: TextFormField(
                      controller: _nameController,
                      style: const TextStyle(
                        fontSize: 16,
                      ),
                      decoration: CustomTheme().inputDecoration(),
                      keyboardType: TextInputType.multiline,
                      minLines: 2,
                      maxLines: 3,
                      onChanged: (value) {
                        setState(() {
                          _nameController.text = value.toString();
                          widget.onHandleChangeInput('nama', value);
                        });
                      },
                    ),
                    req: true,
                  ),
                  CustomTheme().vGap('xl'),
                  // FormInputText(
                  //   formController: _skuController,
                  //   label: 'SKU',
                  //   fieldName: 'sku',
                  //   onChange: (value) {
                  //     setState(() {
                  //       _skuController.text = value.toString();
                  //       widget.onHandleChangeInput('sku', value);
                  //     });
                  //   },
                  // ),
                  FormGroupTextMultiline(
                    label: 'SKU',
                    formControl: TextFormField(
                      controller: _skuController,
                      style: const TextStyle(
                        fontSize: 16,
                      ),
                      decoration: CustomTheme().inputDecoration(),
                      keyboardType: TextInputType.multiline,
                      minLines: 2,
                      maxLines: 3,
                      onChanged: (value) {
                        setState(() {
                          _skuController.text = value.toString();
                          widget.onHandleChangeInput('sku', value);
                        });
                      },
                    ),
                    req: true,
                  ),
                  CustomTheme().vGap('xl'),
                  // FormInputText(
                  //   formController: _barcodeController,
                  //   label: 'Barcode',
                  //   fieldName: 'barcode',
                  //   onChange: (value) {
                  //     setState(() {
                  //       _barcodeController.text = value.toString();
                  //       widget.onHandleChangeInput('barcode', value);
                  //     });
                  //   },
                  // ),
                  FormGroupTextMultiline(
                    label: 'Barcode',
                    formControl: TextFormField(
                      controller: _barcodeController,
                      style: const TextStyle(
                        fontSize: 16,
                      ),
                      decoration: CustomTheme().inputDecoration(),
                      keyboardType: TextInputType.multiline,
                      minLines: 2,
                      maxLines: 3,
                      onChanged: (value) {
                        setState(() {
                          _barcodeController.text = value.toString();
                          widget.onHandleChangeInput('barcode', value);
                        });
                      },
                    ),
                    req: true,
                  ),
                  CustomTheme().vGap('xl'),
                  FormImage(
                    fieldName: 'image',
                    required: false,
                    onChange: (fieldName, value) {
                      setState(() {
                        widget.onHandleChangeInput('gambar', value);
                      });
                    },
                  ),
                ],
              ),
            ),
          ),
        ));
  }
}

import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/form/form_dropdown.dart';
import 'package:panen_uang_app/components/form/form_group_text_multiline.dart';
import 'package:panen_uang_app/components/form/form_input_number.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/models/persediaan/unit.dart';

class TabPurchase extends StatefulWidget {
  // ignore: prefer_typing_uninitialized_variables
  final formData;
  // ignore: prefer_typing_uninitialized_variables
  final onHandleChangeInput;
  const TabPurchase(
      {super.key, required this.formData, required this.onHandleChangeInput});

  @override
  State<TabPurchase> createState() => _TabPurchaseState();
}

class _TabPurchaseState extends State<TabPurchase> {
  final UnitService _unitService = UnitService();
  final TextEditingController _unitPriceController = TextEditingController();
  final TextEditingController _stokController = TextEditingController();

  late List<dynamic> unitOption = [];

  Future<void> _fetchUnitOption() async {
    try {
      await _unitService.fetchOption(isInitialLoad: true);
      setState(() {
        unitOption = _unitService.listOption;
      });
    } catch (e) {
      throw Exception("Error fetching category unit: $e");
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchUnitOption();
    if (widget.formData['harga_beli'] != null) {
      _unitPriceController.text = widget.formData['harga_beli'].toString();
    }

    if (widget.formData['min_stok'] != null) {
      _stokController.text = widget.formData['min_stok'].toString();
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
                    label: 'Satuan',
                    options: unitOption,
                    onChange: (value) {
                      setState(() {
                        widget.onHandleChangeInput('satuan_beli_id', value);
                      });
                    },
                    selectedValue: widget.formData['satuan_beli_id'],
                    req: true,
                  ),
                  CustomTheme().vGap('xl'),
                  // FormInputText(
                  //   formController: _unitPriceController,
                  //   label: 'Harga Beli',
                  //   fieldName: '',
                  //   onChange: (value) {
                  //     setState(() {
                  //       _unitPriceController.text = value.toString();
                  //       widget.onHandleChangeInput('harga_beli', value);
                  //     });
                  //   },
                  // ),
                  // FormGroupTextMultiline(
                  //   label: 'Harga Beli',
                  //   formControl: TextFormField(
                  //     controller: _unitPriceController,
                  //     style: const TextStyle(
                  //       fontSize: 16,
                  //     ),
                  //     decoration: CustomTheme().inputDecoration(),
                  //     keyboardType: TextInputType.multiline,
                  //     minLines: 1,
                  //     maxLines: 2,
                  //     onChanged: (value) {
                  //       setState(() {
                  //         _unitPriceController.text = value.toString();
                  //         widget.onHandleChangeInput('harga_beli', value);
                  //       });
                  //     },
                  //   ),
                  //   req: true,
                  // ),
                  FormInputNumber(
                    formController: _unitPriceController,
                    label: 'Harga Beli',
                    required: true,
                    fieldName: 'harga_beli',
                    onChange: (value) => {
                      setState(() {
                        _unitPriceController.text = value.toString();
                        widget.onHandleChangeInput('harga_beli', value);
                      })
                    },
                  ),
                  CustomTheme().vGap('xl'),
                  // FormInputText(
                  //   formController: _stokController,
                  //   label: 'Min. Stok',
                  //   fieldName: '',
                  //   onChange: (value) {
                  //     setState(() {
                  //       _stokController.text = value.toString();
                  //       widget.onHandleChangeInput('min_stok', value);
                  //     });
                  //   },
                  // ),
                  FormGroupTextMultiline(
                    label: 'Stok',
                    formControl: TextFormField(
                      controller: _stokController,
                      style: const TextStyle(
                        fontSize: 16,
                      ),
                      decoration: CustomTheme().inputDecoration(),
                      keyboardType: TextInputType.multiline,
                      minLines: 1,
                      maxLines: 2,
                      onChanged: (value) {
                        setState(() {
                          _stokController.text = value.toString();
                          widget.onHandleChangeInput('min_stok', value);
                        });
                      },
                    ),
                    req: true,
                  ),
                ],
              ),
            ),
          ),
        ));
  }
}

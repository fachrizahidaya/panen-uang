import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/dataview/view_text.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/helpers/helper.dart';
import 'package:panen_uang_app/models/persediaan/unit.dart';

class TabPurchase extends StatefulWidget {
  // ignore: prefer_typing_uninitialized_variables
  final data;
  // ignore: prefer_typing_uninitialized_variables
  final onHandleChangeInput;

  const TabPurchase({super.key, this.data, this.onHandleChangeInput});

  @override
  State<TabPurchase> createState() => _TabPurchaseState();
}

class _TabPurchaseState extends State<TabPurchase> {
  final UnitService _unitService = UnitService();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _stockController = TextEditingController();

  late List<dynamic> unitOption = [];

  Future<void> _fetchUnitOption() async {
    try {
      await _unitService.fetchOption(isInitialLoad: true);
      setState(() {
        unitOption = _unitService.listOption;
      });
    } catch (e) {
      throw Exception("Error fetching unit option: $e");
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchUnitOption();
    _priceController.text = widget.data[0]['harga_beli'].toString();
    _stockController.text = widget.data[0]['min_stok'].toString();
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
                            viewLabel: 'Satuan Beli',
                            viewValue:
                                data[0]['satuan_beli']['nama'].toString(),
                          ),
                          // FormDropdown(
                          //   label: 'Satuan',
                          //   options: unitOption,
                          //   onChange: (value) {
                          //     setState(() {
                          //       widget.onHandleChangeInput('satuan_beli_id', value);
                          //     });
                          //   },
                          //   selectedValue: data[0]['satuan_beli']['id'],
                          //   req: true,
                          // ),
                          CustomTheme().vGap('xl'),
                          ViewText(
                            viewLabel: 'Harga Beli',
                            viewValue:
                                Helper().numberFormat(data[0]['harga_beli']),
                          ),
                          // FormInputNumber(
                          //   formController: _priceController,
                          //   label: 'Harga Beli',
                          //   required: true,
                          //   fieldName: 'harga_beli',
                          //   onChange: (value) => {
                          //     setState(
                          //       () {
                          //         widget.onHandleChangeInput('harga_beli', value);
                          //       },
                          //     ),
                          //   },
                          // ),
                          CustomTheme().vGap('xl'),
                          ViewText(
                            viewLabel: 'Min. Stok',
                            viewValue: '${data[0]['min_stok']}',
                          ),
                          // FormInputNumber(
                          //   formController: _stockController,
                          //   label: 'Min Stok',
                          //   required: true,
                          //   fieldName: 'min_stok',
                          //   onChange: (value) => {
                          //     setState(
                          //       () {
                          //         widget.onHandleChangeInput('min_stok', value);
                          //       },
                          //     ),
                          //   },
                          // ),
                        ])
                  : Container(),
            ),
          ),
        ));
  }
}

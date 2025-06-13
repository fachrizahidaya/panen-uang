import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/dataview/view_text.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/helpers/helper.dart';
import 'package:panen_uang_app/models/persediaan/unit.dart';

class TabSupplySales extends StatefulWidget {
  // ignore: prefer_typing_uninitialized_variables
  final data;
  // ignore: prefer_typing_uninitialized_variables
  final onHandleChangeInput;

  const TabSupplySales({super.key, this.data, this.onHandleChangeInput});

  @override
  State<TabSupplySales> createState() => _TabSupplySalesState();
}

class _TabSupplySalesState extends State<TabSupplySales> {
  final UnitService _unitService = UnitService();
  final TextEditingController _priceController = TextEditingController();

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
    _priceController.text =
        widget.data[0]['satuan_barang'][0]['harga_satuan'].toString();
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
                            viewLabel: 'Satuan',
                            viewValue: data[0]['satuan_barang'][0]['satuan']
                                ['nama'],
                          ),
                          // FormDropdown(
                          //   label: 'Satuan',
                          //   options: unitOption,
                          //   onChange: (value) {
                          //     setState(() {
                          //       widget.onHandleChangeInput(
                          //           'satuan_barang_id', value);
                          //     });
                          //   },
                          //   selectedValue: data[0]['satuan_barang'][0]['satuan_id'],
                          //   req: true,
                          // ),
                          CustomTheme().vGap('xl'),
                          ViewText(
                            viewLabel: 'Harga Setoran',
                            viewValue: Helper().numberFormat(
                                data[0]['satuan_barang'][0]['harga_satuan']),
                          ),
                          // FormInputNumber(
                          //   formController: _priceController,
                          //   label: 'Harga Setoran',
                          //   required: true,
                          //   fieldName: 'harga_satuan',
                          //   onChange: (value) => {
                          //     setState(
                          //       () {
                          //         widget.onHandleChangeInput('harga_satuan', value);
                          //       },
                          //     ),
                          //   },
                          // ),
                          CustomTheme().vGap('xl'),
                          ViewText(
                            viewLabel: 'Konversi',
                            viewValue:
                                '${data[0]['satuan_barang'][0]['konversi']}',
                          ),
                        ])
                  : Container(),
            ),
          ),
        ));
  }
}

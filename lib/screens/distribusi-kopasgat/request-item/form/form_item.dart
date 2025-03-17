import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/dataview/view_text.dart';
import 'package:panen_uang_app/components/form/form_dropdown.dart';
import 'package:panen_uang_app/components/form/form_input_number.dart';
import 'package:panen_uang_app/components/form/form_select.dart';
import 'package:panen_uang_app/components/form/select_dialog.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/helpers/helper.dart';
import 'package:panen_uang_app/models/master-data/kopasgat.dart';
import 'package:panen_uang_app/models/persediaan/item.dart';
import 'package:panen_uang_app/models/persediaan/warehouse.dart';
import 'package:provider/provider.dart';

class FormItem extends StatefulWidget {
  // ignore: prefer_typing_uninitialized_variables
  final formData;
  // ignore: prefer_typing_uninitialized_variables
  final editBarang;

  const FormItem({super.key, this.editBarang, this.formData});

  @override
  State<FormItem> createState() => _FormItemState();
}

class _FormItemState extends State<FormItem> {
  final GlobalKey<FormState> _formBarangKey = GlobalKey();

  final ItemService _itemService = ItemService();
  final WarehouseService _warehouseService = WarehouseService();
  final TextEditingController _hargaSatuanController = TextEditingController();
  final TextEditingController _discountController = TextEditingController();
  final TextEditingController _totalController = TextEditingController();
  final TextEditingController _qtyController = TextEditingController();

  late List<dynamic> itemOption = [];
  late List<dynamic> dataViewItem = [];
  late List<dynamic> unitOption = [];
  late List<dynamic> warehouseOption = [];
  late int stokTersedia = 0;

  Map<String, dynamic> itemData = {
    'barang': {'id': '', 'nama': ''},
    'barang_id': '',
    'nama_barang': '',
    'qty': '',
    'satuan_id': null,
    'nama_satuan': '',
    // 'harga_satuan': 0,
    // 'diskon': 0,
    // 'total': 0,
    'gudang_id': null,
    'nama_gudang': '',
  };

  Future<void> _fetchItemOption() async {
    try {
      await _itemService.fetchOption(isInitialLoad: true);
      setState(() {
        itemOption = _itemService.listOption;
      });
    } catch (e) {
      throw Exception("Error fetching barang option: $e");
    }
  }

  Future<void> _fetchWarehouseOption() async {
    try {
      await _warehouseService.fetchOption(isInitialLoad: true);
      // await Provider.of<KopasgatService>(context, listen: false)
      //     .getDataOption();

      // final List<dynamic> tempGudang =
      //     Provider.of<KopasgatService>(context, listen: false).dataGudangOption;
      setState(() {
        // warehouseOption = tempGudang;
        warehouseOption = _warehouseService.listOption;

        itemData['gudang_id'] = _warehouseService.listOption[0]['value'];
      });
    } catch (e) {
      throw Exception("Error fetching gudang option: $e");
    }
  }

  Future<void> _fetchFilterItem(itemId) async {
    try {
      await _itemService.fetchFilter(itemId);

      List<dynamic> tempUnitItem = [];
      for (var value in _itemService.dataView[0]['satuan_barang']) {
        tempUnitItem.add(
            {'label': value['satuan']['nama'], 'value': value['satuan_id']});
      }
      setState(() {
        dataViewItem = _itemService.dataView;
        unitOption = tempUnitItem;
        itemData['harga_satuan'] =
            _itemService.dataView[0]['satuan_barang'][0]['harga_satuan'];
        _hargaSatuanController.text = Helper()
            .numberFormat(
                _itemService.dataView[0]['satuan_barang'][0]['harga_satuan'])
            .toString();
      });
    } catch (e) {
      throw Exception("Error fetching barang option: $e");
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchItemOption();
    _fetchWarehouseOption();

    if (widget.editBarang != null) {
      setState(() {
        itemData = widget.editBarang;
        _fetchFilterItem(itemData['barang_id'].toString());
        _qtyController.text = itemData['qty'].toString();
      });
    }
  }

  @override
  void dispose() {
    // Dispose of the controller to free up resources
    _qtyController.dispose();
    super.dispose();
  }

  _selectItem() {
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
            options: itemOption,
            selected: itemData['barang_id'].toString(),
            handleChangeValue: (e) {
              setState(() {
                itemData['barang_id'] = e['value'].toString();
                itemData['nama_barang'] = e['label'].toString();
                itemData['barang']['id'] = e['value'].toString();
                itemData['barang']['nama'] = e['label'].toString();
                _fetchFilterItem(e['value'].toString());
                _discountController.text = '0';
              });
              // _fetchStokGudangOption();
            });
      },
    );
  }

  // _selectSatuan() {
  //   showModalBottomSheet(
  //     context: context,
  //     useSafeArea: true,
  //     shape: const RoundedRectangleBorder(
  //       borderRadius: BorderRadius.vertical(
  //         top: Radius.circular(16),
  //       ),
  //     ),
  //     backgroundColor: Colors.white,
  //     isScrollControlled: true,
  //     builder: (BuildContext context) {
  //       return SelectDialog(
  //           label: 'Satuan',
  //           options: satuanBarangOption,
  //           selected: dataBarang['satuan_id'].toString(),
  //           handleChangeValue: (e) {
  //             setState(() {
  //               dataBarang['satuan_id'] = e['value'].toString();
  //               dataBarang['nama_satuan'] = e['label'].toString();
  //             });
  //           });
  //     },
  //   );
  // }

  _selectGudang(warehouseId) {
    // showModalBottomSheet(
    //   context: context,
    //   useSafeArea: true,
    //   shape: const RoundedRectangleBorder(
    //     borderRadius: BorderRadius.vertical(
    //       top: Radius.circular(16),
    //     ),
    //   ),
    //   backgroundColor: Colors.white,
    //   isScrollControlled: true,
    //   builder: (BuildContext context) {
    //     return SelectDialog(
    //         label: 'Gudang',
    //         options: gudangOption,
    //         selected: itemData['gudang_id'].toString(),
    //         handleChangeValue: (e) {
    //           setState(() {
    //             itemData['gudang_id'] = e['value'].toString();
    //             itemData['nama_gudang'] = e['label'].toString();
    //           });
    //           _fetchStokGudangOption();
    //         });
    //   },
    // );
    final filtered =
        warehouseOption.where((element) => element['value'] == warehouseId);
    setState(() {
      itemData['gudang_id'] = filtered.first['value'];
      itemData['nama_gudang'] = filtered.first['label'];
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
                    // ViewText(
                    //     viewLabel: 'Stok Tersedia',
                    //     viewValue: stokTersedia.toString()),
                    CustomTheme().vGap('xl'),
                    FormSelect(
                      label: 'Barang',
                      onTap: () => _selectItem(),
                      selectedLabel: itemData['nama_barang'],
                      selectedValue: itemData['barang_id'],
                      required: true,
                    ),
                    CustomTheme().vGap('xl'),
                    FormDropdown(
                      label: 'Satuan',
                      options: unitOption,
                      onChange: (value) {
                        setState(() {
                          itemData['satuan_id'] = value;
                        });
                      },
                      selectedValue: itemData['satuan_id'],
                      req: true,
                    ),
                    CustomTheme().vGap('xl'),
                    FormInputNumber(
                      formController: _qtyController,
                      label: 'Qty',
                      required: true,
                      fieldName: 'qty',
                      onChange: (value) => {
                        // setState(
                        //   () {
                        //     if (value <= widget.editBarang['qty']) {
                        //       itemData['qty'] = value;
                        //       // itemData['total'] =
                        //       //     (value * itemData['harga_satuan']) -
                        //       //         itemData['diskon'];
                        //       // _totalController.text = Helper()
                        //       //     .numberFormat(
                        //       //         (value * itemData['harga_satuan']) -
                        //       //             itemData['diskon'])
                        //       //     .toString();
                        //       _qtyController.text = value.toString();
                        //     } else {
                        //       _qtyController.text =
                        //           widget.editBarang['qty'].toString();
                        //     }
                        //   },
                        // ),
                        setState(
                          () {
                            itemData['qty'] = value;
                            // itemData['total'] =
                            //     (value * itemData['harga_satuan']) -
                            //         itemData['diskon'];
                            // _totalController.text = Helper()
                            //     .numberFormat(
                            //         (value * itemData['harga_satuan']) -
                            //             itemData['diskon'])
                            //     .toString();
                            _qtyController.text = value.toString();
                          },
                        ),
                      },
                    ),
                    // CustomTheme().vGap('xl'),
                    // FormInputNumber(
                    //   formController: _hargaSatuanController,
                    //   label: 'Harga Satuan',
                    //   required: true,
                    //   fieldName: 'harga_satuan',
                    //   onChange: (value) => {},
                    //   disabled: true,
                    // ),
                    // CustomTheme().vGap('xl'),
                    // FormInputNumber(
                    //   formController: _discountController,
                    //   label: 'Diskon',
                    //   required: false,
                    //   fieldName: 'diskon',
                    //   onChange: (value) => {
                    //     setState(
                    //       () {
                    //         itemData['diskon'] = value;
                    //         itemData['total'] =
                    //             ((itemData['qty'] * itemData['harga_satuan']) -
                    //                 value);
                    //         _totalController.text = Helper()
                    //             .numberFormat((itemData['qty'] *
                    //                     itemData['harga_satuan']) -
                    //                 value)
                    //             .toString();
                    //       },
                    //     ),
                    //   },
                    // ),
                    // CustomTheme().vGap('xl'),
                    // FormInputNumber(
                    //   formController: _totalController,
                    //   label: 'Total',
                    //   required: true,
                    //   fieldName: 'total',
                    //   onChange: (value) => {},
                    //   disabled: true,
                    // ),
                    CustomTheme().vGap('xl'),
                    FormDropdown(
                      label: 'Gudang',
                      options: warehouseOption,
                      onChange: (value) {
                        setState(() {
                          itemData['gudang_id'] = value;
                        });
                      },
                      selectedValue: itemData['gudang_id'],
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

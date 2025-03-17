import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/dataview/view_text.dart';
import 'package:panen_uang_app/components/form/form_dropdown.dart';
import 'package:panen_uang_app/components/form/form_input_number.dart';
import 'package:panen_uang_app/components/form/form_select.dart';
import 'package:panen_uang_app/components/form/select_dialog.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/helpers/helper.dart';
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
  final TextEditingController _hargaSatuanController = TextEditingController();
  final TextEditingController _totalController = TextEditingController();
  final TextEditingController _qtyController = TextEditingController();

  late List<dynamic> barangOption = [];
  late List<dynamic> dataViewBarang = [];
  late List<dynamic> satuanBarangOption = [];
  late List<dynamic> gudangOption = [];
  late List<dynamic> tipeOption = ['Penambahan', 'Pengurangan'];
  late int stokTersedia = 0;

  Map<String, dynamic> dataBarang = {
    'barang': {'id': '', 'nama': ''},
    'barang_id': '',
    'nama_barang': '',
    'qty': '',
    'pemindahan_barang_id': null,
    'satuan_id': null,
    'nama_satuan': '',
  };

  Future<void> _fetchItemOption() async {
    try {
      await _itemService.fetchOption(isInitialLoad: true);
      setState(() {
        barangOption = _itemService.listOption;
      });
    } catch (e) {
      throw Exception("Error fetching barang option: $e");
    }
  }

  Future<void> _fetchWarehouseOption() async {
    try {
      await _gudangService.fetchOption(isInitialLoad: true);
      setState(() {
        gudangOption = _gudangService.listOption;
        dataBarang['gudang_id'] = _gudangService.listOption[0]['value'];
        // dataBarang['nama_gudang'] =
        //     _gudangService.listOption[0]['label'].toString() ?? '';
      });
    } catch (e) {
      throw Exception("Error fetching gudang option: $e");
    }
  }

  Future<void> _fetchFilterItem(itemId) async {
    try {
      await _itemService.fetchFilter(itemId);

      List<dynamic> tempSatuanBarang = [];
      for (var value in _itemService.dataView[0]['satuan_barang']) {
        tempSatuanBarang.add(
            {'label': value['satuan']['nama'], 'value': value['satuan_id']});
      }
      setState(() {
        dataViewBarang = _itemService.dataView;
        satuanBarangOption = tempSatuanBarang;
        dataBarang['harga_satuan'] =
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

  Future<void> _fetchStokGudangOption() async {
    try {
      setState(() {
        stokTersedia = 0;
      });
      await _itemService.fetchStokGudang(dataBarang['barang_id'].toString(),
          dataBarang['gudang_id'].toString());
      setState(() {
        stokTersedia = _itemService.dataStokGudang[0]['total_stok'];
      });
    } catch (e) {
      throw Exception("Error fetching stok gudang: $e");
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchItemOption();
    _fetchWarehouseOption();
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
                _fetchFilterItem(e['value'].toString());
              });
              _fetchStokGudangOption();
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

  // _selectGudang() {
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
  //           label: 'Gudang',
  //           options: gudangOption,
  //           selected: dataBarang['gudang_id'].toString(),
  //           handleChangeValue: (e) {
  //             setState(() {
  //               dataBarang['gudang_id'] = e['value'].toString();
  //               dataBarang['nama_gudang'] = e['label'].toString();
  //             });
  //             _fetchStokGudangOption();
  //           });
  //     },
  //   );
  // }

  Future<void> _submit() async {
    if (_formBarangKey.currentState!.validate()) {
      _formBarangKey.currentState?.save();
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
                    ViewText(
                        viewLabel: 'Stok Tersedia',
                        viewValue: stokTersedia.toString()),
                    CustomTheme().vGap('xl'),

                    FormSelect(
                      label: 'Barang',
                      onTap: () => _selectBarang(),
                      selectedLabel: dataBarang['nama_barang'],
                      selectedValue: dataBarang['barang_id'],
                      required: false,
                    ),
                    CustomTheme().vGap('xl'),
                    FormDropdown(
                      label: 'Satuan',
                      options: satuanBarangOption,
                      onChange: (value) {
                        setState(() {
                          dataBarang['satuan_id'] = value;
                        });
                      },
                      selectedValue: dataBarang['satuan_id'],
                    ),
                    // CustomTheme().vGap('xl'),
                    // FormDropdown(
                    //   label: 'Tipe Penyesuaian',
                    //   options: tipeOption,
                    //   onChange: (value) {
                    //     setState(() {
                    //       dataBarang['tipe'] = value;
                    //     });
                    //   },
                    //   selectedValue: dataBarang['Penambahan'],
                    //   required: true,
                    // ),
                    CustomTheme().vGap('xl'),
                    FormInputNumber(
                      formController: _qtyController,
                      label: 'Qty Terima',
                      required: false,
                      fieldName: 'qty',
                      onChange: (value) => {
                        setState(
                          () {
                            if (value <= stokTersedia) {
                              dataBarang['qty'] = value;
                              dataBarang['total'] =
                                  (value * dataBarang['harga_satuan']) -
                                      dataBarang['diskon'];
                              _totalController.text = Helper()
                                  .numberFormat(
                                      (value * dataBarang['harga_satuan']) -
                                          dataBarang['diskon'])
                                  .toString();
                              _qtyController.text = value.toString();
                            } else {
                              _qtyController.text =
                                  dataBarang['qty'].toString();
                            }
                          },
                        ),
                      },
                    ),
                    // CustomTheme().vGap('xl'),
                    // FormDropdown(
                    //   label: 'Gudang',
                    //   options: gudangOption,
                    //   onChange: (value) {
                    //     setState(() {
                    //       dataBarang['gudang_id'] = value;
                    //     });
                    //   },
                    //   selectedValue: dataBarang['gudang_id'],
                    //   required: true,
                    // ),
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

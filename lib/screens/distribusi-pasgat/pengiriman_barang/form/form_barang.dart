import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/dataview/view_text.dart';
import 'package:panen_uang_app/components/form/form_dropdown.dart';
import 'package:panen_uang_app/components/form/form_input_number.dart';
import 'package:panen_uang_app/components/form/form_select.dart';
import 'package:panen_uang_app/components/form/select_dialog.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/models/master-data/pasgat.dart';
import 'package:panen_uang_app/models/persediaan/item.dart';
import 'package:panen_uang_app/models/persediaan/warehouse.dart';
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

  final ItemService _itemService = ItemService();
  final WarehouseService _gudangSumberService = WarehouseService();
  final TextEditingController _qtyController = TextEditingController();
  final TextEditingController _qtyKirimController = TextEditingController();

  late List<dynamic> barangOption = [];
  late List<dynamic> dataViewBarang = [];
  late List<dynamic> satuanBarangOption = [];
  late List<dynamic> gudangSumberOption = [];
  late List<dynamic> gudangTujuanOption = [];
  late int stokTersedia = 0;

  Map<String, dynamic> dataBarang = {
    'nama_referensi': null,
    'no_referensi': null,
    'referensi_id': null,
    'referensi_detail_id': null,
    'barang_id': null,
    'no_pesanan': null,
    'alamat_pengiriman': '',
    'sku': '',
    'nama_barang': '',
    'satuan_id': null,
    'nama_satuan': '',
    'qty_permintaan': 0,
    'qty_kirim': 0,
    'gudang_sumber_id': null,
    'nama_gudang_sumber': '',
    'gudang_tujuan_id': null,
    'nama_gudang_tujuan': '',
    'satuan_barang': [],
  };

  Future<void> _fetchBarangOption() async {
    try {
      await _itemService.fetchOption(isInitialLoad: true);
      setState(() {
        barangOption = _itemService.listOption;
      });
    } catch (e) {
      throw Exception("Error fetching barang option: $e");
    }
  }

  Future<void> _getGudangSumberOption() async {
    try {
      await _gudangSumberService.fetchOption(isInitialLoad: true);
      setState(() {
        gudangSumberOption = _gudangSumberService.listOption;
        dataBarang['gudang_sumber_id'] =
            _gudangSumberService.listOption[0]['value'];
        dataBarang['nama_gudang_sumber'] =
            _gudangSumberService.listOption[0]['label'];
      });
    } catch (e) {
      throw Exception("Error get gudang sumber option: $e");
    }
  }

  Future<void> _getGudangTujuanOption() async {
    try {
      await Provider.of<PasgatService>(context, listen: false)
          .getDataGudang(widget.formData['pasgat_id']);

      final List<dynamic> tempGudangTujuan =
          // ignore: use_build_context_synchronously
          Provider.of<PasgatService>(context, listen: false).dataGudangOption;

      setState(() {
        gudangTujuanOption = tempGudangTujuan;
        dataBarang['gudang_tujuan_id'] = tempGudangTujuan[0]['value'];
        dataBarang['nama_gudang_tujuan'] = tempGudangTujuan[0]['label'];
      });
    } catch (e) {
      throw Exception("Error get gudang tujuan option: $e");
    }
  }

  Future<void> _fetchFilterBarang(barangId) async {
    try {
      await _itemService.fetchFilter(barangId);

      List<dynamic> tempSatuanBarang = [];
      for (var value in _itemService.dataView[0]['satuan_barang']) {
        tempSatuanBarang.add(
            {'label': value['satuan']['nama'], 'value': value['satuan_id']});
      }

      setState(() {
        satuanBarangOption.clear();
        dataViewBarang = _itemService.dataView;
        satuanBarangOption.addAll(tempSatuanBarang);
      });
    } catch (e) {
      throw Exception("Error fetching barang option: $e");
    }
  }

  Future<void> _fetchStokGudangOption() async {
    try {
      await _itemService.fetchStokGudang(
          dataBarang['barang_id'], dataBarang['gudang_sumber_id']);
      setState(() {
        stokTersedia = 0;
        stokTersedia = _itemService.dataStokGudang[0]['total_stok'];
      });
    } catch (e) {
      throw Exception("Error fetching stok gudang: $e");
    }
  }

  @override
  void initState() {
    super.initState();
    _initializeForm();

    if (widget.editBarang != null) {
      setState(() {
        dataBarang = widget.editBarang;
        _fetchFilterBarang(dataBarang['barang_id'].toString());
        _qtyController.text = dataBarang['qty'].toString();
      });
    }
  }

  Future<void> _initializeForm() async {
    await _fetchBarangOption();
    await _getGudangSumberOption();
    await _getGudangTujuanOption();

    if (widget.editBarang != null) {
      dataBarang = widget.editBarang;
      _qtyController.text = dataBarang['qty_permintaan'].toString();
      _qtyKirimController.text = dataBarang['qty_kirim'].toString();
      await _fetchFilterBarang(dataBarang['barang_id'].toString());
      await _fetchStokGudangOption();
      setState(() {});
    } else {
      await _fetchStokGudangOption();
    }
  }

  @override
  void dispose() {
    // Dispose of the controller to free up resources
    _qtyController.dispose();
    _qtyKirimController.dispose();
    super.dispose();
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
                _fetchFilterBarang(e['value'].toString());
              });
              _fetchStokGudangOption();
            });
      },
    );
  }

  _selectGudangSumber(gudangId) {
    final filtered =
        gudangSumberOption.where((element) => element['value'] == gudangId);
    setState(() {
      dataBarang['gudang_sumber_id'] = filtered.first['value'];
      dataBarang['nama_gudang_sumber'] = filtered.first['label'];
    });
  }

  _selectGudangTujuan(gudangId) {
    final filtered =
        gudangTujuanOption.where((element) => element['value'] == gudangId);
    setState(() {
      dataBarang['gudang_tujuan_id'] = filtered.first['value'];
      dataBarang['nama_gudang_tujuan'] = filtered.first['label'];
    });
  }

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
                    dataBarang['referensi_id'] != null
                        ? Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ViewText(
                                viewLabel: 'No. Permintaan',
                                viewValue:
                                    dataBarang['no_referensi'].toString(),
                              ),
                              CustomTheme().vGap('xl'),
                              ViewText(
                                viewLabel: 'Barang',
                                viewValue: dataBarang['nama_barang'].toString(),
                              ),
                              CustomTheme().vGap('xl'),
                              FormDropdown(
                                label: 'Gudang Sumber',
                                options: gudangSumberOption,
                                onChange: (value) {
                                  _selectGudangSumber(value);
                                  _fetchStokGudangOption();
                                },
                                selectedValue:
                                    // null
                                    dataBarang['gudang_sumber_id'],
                                req: true,
                              ),
                              CustomTheme().vGap('xl'),
                              ViewText(
                                  viewLabel: 'Stok Tersedia',
                                  viewValue: stokTersedia.toString()),
                              CustomTheme().vGap('xl'),
                              ViewText(
                                viewLabel: 'Satuan',
                                viewValue: dataBarang['nama_satuan'].toString(),
                              ),
                            ],
                          )
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              FormSelect(
                                label: 'Barang',
                                onTap: () => _selectBarang(),
                                selectedLabel: dataBarang['nama_barang'],
                                selectedValue:
                                    dataBarang['barang_id'].toString(),
                                required: true,
                              ),
                              CustomTheme().vGap('xl'),
                              FormDropdown(
                                label: 'Gudang Sumber',
                                options: gudangSumberOption,
                                onChange: (value) {
                                  _selectGudangSumber(value);
                                },
                                selectedValue: dataBarang['gudang_sumber_id'],
                                req: true,
                              ),
                              CustomTheme().vGap('xl'),
                              ViewText(
                                  viewLabel: 'Stok Tersedia',
                                  viewValue: stokTersedia.toString()),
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
                                req: true,
                              ),
                            ],
                          ),
                    CustomTheme().vGap('xl'),
                    FormInputNumber(
                      formController: _qtyKirimController,
                      label: 'Qty Kirim',
                      required: true,
                      fieldName: 'qty_kirim',
                      onChange: (value) => {
                        setState(
                          () {
                            if (value <= stokTersedia) {
                              dataBarang['qty_kirim'] = value;
                              _qtyKirimController.text = value.toString();
                            } else {
                              _qtyKirimController.text =
                                  dataBarang['qty_kirim'].toString();
                            }
                          },
                        ),
                      },
                    ),
                    CustomTheme().vGap('xl'),
                    FormDropdown(
                      label: 'Gudang Tujuan',
                      options: gudangTujuanOption,
                      onChange: (value) {
                        _selectGudangTujuan(value);
                      },
                      selectedValue: dataBarang['gudang_tujuan_id'],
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

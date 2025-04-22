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

class FormBarang extends StatefulWidget {
  // ignore: prefer_typing_uninitialized_variables
  final formData;
  // ignore: prefer_typing_uninitialized_variables
  final editBarang;
  // ignore: prefer_typing_uninitialized_variables
  final onHandleChangeInput;
  // ignore: prefer_typing_uninitialized_variables
  final hitungTotal;

  const FormBarang(
      {super.key,
      this.formData,
      this.editBarang,
      this.onHandleChangeInput,
      this.hitungTotal});

  @override
  State<FormBarang> createState() => _FormBarangState();
}

class _FormBarangState extends State<FormBarang> {
  final GlobalKey<FormState> _formBarangKey = GlobalKey();

  final ItemService _itemService = ItemService();
  final WarehouseService _gudangService = WarehouseService();
  final TextEditingController _hargaSatuanController = TextEditingController();
  final TextEditingController _diskonController = TextEditingController();
  final TextEditingController _totalController = TextEditingController();
  final TextEditingController _qtyController = TextEditingController();
  final TextEditingController _subTotalController = TextEditingController();

  late List<dynamic> barangOption = [];
  late List<dynamic> dataViewBarang = [];
  late List<dynamic> satuanBarangOption = [];
  late List<dynamic> gudangOption = [];
  late int stokTersedia = 0;

  Map<String, dynamic> dataBarang = {
    'barang': {'id': '', 'nama': ''},
    'barang_id': '',
    'nama_barang': '',
    'qty': '',
    'satuan_id': null,
    'nama_satuan': '',
    'harga_satuan': 0,
    'diskon': 0,
    'total': 0,
    'gudang_id': null,
    'nama_gudang': '',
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

  Future<void> _fetchGudangOption() async {
    try {
      await _gudangService.fetchOption(isInitialLoad: true);
      setState(() {
        gudangOption = _gudangService.listOption;
        dataBarang['gudang_id'] = _gudangService.listOption[0]['value'];
        dataBarang['nama_gudang'] = _gudangService.listOption[0]['label'];
        widget.formData['gudang']['id'] = _gudangService.listOption[0]['value'];
        widget.formData['gudang']['nama'] =
            _gudangService.listOption[0]['label'];
        // dataBarang['nama_gudang'] =
        //     _gudangService.listOption[0]['label'].toString() ?? '';
      });
    } catch (e) {
      throw Exception("Error fetching gudang option: $e");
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
    _fetchBarangOption();
    _fetchGudangOption();

    if (widget.editBarang != null) {
      setState(() {
        dataBarang = widget.editBarang;
        _fetchFilterBarang(dataBarang['barang_id'] != null
            ? dataBarang['barang_id'].toString()
            : widget.formData['barang']['id']
                ? widget.formData['barang']['id'].toString()
                : dataBarang['barang']['id'].toString());
        _qtyController.text = dataBarang['qty'].toString();
        _diskonController.text = dataBarang['diskon'].toString();
        _totalController.text = Helper()
            .numberFormat(dataBarang['total'] ?? widget.formData['total'])
            .toString();
        _subTotalController.text = Helper()
            .numberFormat(dataBarang['subtotal'] ?? widget.formData['subtotal'])
            .toString();
      });
    }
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
            selected: dataBarang['barang_id'] != null
                ? dataBarang['barang_id'].toString()
                : widget.formData['barang']['id'].toString(),
            handleChangeValue: (e) {
              setState(() {
                widget.formData['barang_id'] = e['value'].toString();
                widget.formData['nama_barang'] = e['label'].toString();
                widget.formData['barang']['id'] = e['value'].toString();
                widget.formData['barang']['nama'] = e['label'].toString();
                dataBarang['barang_id'] = e['value'].toString();
                dataBarang['nama_barang'] = e['label'].toString();
                dataBarang['barang']['id'] = e['value'].toString();
                dataBarang['barang']['nama'] = e['label'].toString();
                _fetchFilterBarang(e['value'].toString());
                _diskonController.text = '0';
              });
              _fetchStokGudangOption();
            });
      },
    );
  }

  Future<void> _submit() async {
    if (_formBarangKey.currentState!.validate()) {
      _formBarangKey.currentState?.save();
      widget.onHandleChangeInput('total', dataBarang['total']);
      widget.onHandleChangeInput('subtotal', dataBarang['subtotal']);
      widget.onHandleChangeInput('diskon', dataBarang['diskon']);
      widget.hitungTotal();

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
                    // ViewText(
                    //     viewLabel: 'Stok Tersedia',
                    //     viewValue: stokTersedia.toString()),
                    CustomTheme().vGap('xl'),
                    FormSelect(
                      label: 'Barang',
                      onTap: () => _selectBarang(),
                      selectedLabel: dataBarang['nama_barang'] ??
                          dataBarang['barang']['nama'] ??
                          widget.formData['barang']['id'].toString(),
                      selectedValue: dataBarang['barang_id'] ??
                          dataBarang['barang']['id'] ??
                          widget.formData['barang']['nama'].toString(),
                      required: true,
                    ),
                    CustomTheme().vGap('xl'),
                    FormDropdown(
                      label: 'Satuan',
                      options: satuanBarangOption,
                      onChange: (value) {
                        setState(() {
                          dataBarang['satuan_id'] = value;
                          dataBarang['barang']['satuan_beli_id'] = value;
                        });
                      },
                      selectedValue: dataBarang['satuan_id'] ??
                          dataBarang['barang']['satuan_beli_id'],
                      req: true,
                    ),
                    CustomTheme().vGap('xl'),
                    FormInputNumber(
                      formController: _qtyController,
                      label: 'Qty',
                      required: true,
                      fieldName: 'qty',
                      onChange: (value) => {
                        setState(
                          () {
                            dataBarang['qty'] = value;
                            dataBarang['subtotal'] =
                                (value * dataBarang['harga_satuan']);
                            _subTotalController.text = Helper()
                                .numberFormat(
                                    (value * dataBarang['harga_satuan']))
                                .toString();
                            dataBarang['total'] =
                                (value * dataBarang['harga_satuan']) -
                                    dataBarang['diskon'];
                            _totalController.text = Helper()
                                .numberFormat(
                                    (value * dataBarang['harga_satuan']) -
                                        dataBarang['diskon'])
                                .toString();
                            dataBarang['qty'] = value;
                            _qtyController.text = value.toString();
                          },
                        ),
                      },
                    ),
                    CustomTheme().vGap('xl'),
                    FormInputNumber(
                      formController: _hargaSatuanController,
                      label: 'Harga Satuan',
                      required: true,
                      fieldName: 'harga_satuan',
                      onChange: (value) => {},
                      disabled: true,
                    ),
                    CustomTheme().vGap('xl'),
                    FormInputNumber(
                      formController: _diskonController,
                      label: 'Diskon',
                      required: false,
                      fieldName: 'diskon',
                      onChange: (value) => {
                        setState(
                          () {
                            dataBarang['diskon'] = value;
                            dataBarang['subtotal'] = ((dataBarang['qty'] *
                                dataBarang['harga_satuan']));
                            _subTotalController.text = Helper()
                                .numberFormat((dataBarang['qty'] *
                                    dataBarang['harga_satuan']))
                                .toString();
                            dataBarang['total'] = ((dataBarang['qty'] *
                                    dataBarang['harga_satuan']) -
                                value);
                            _totalController.text = Helper()
                                .numberFormat((dataBarang['qty'] *
                                        dataBarang['harga_satuan']) -
                                    value)
                                .toString();
                          },
                        ),
                      },
                    ),
                    CustomTheme().vGap('xl'),
                    FormInputNumber(
                      formController: _totalController,
                      label: 'Total',
                      required: true,
                      fieldName: 'total',
                      onChange: (value) => {},
                      disabled: true,
                    ),
                    CustomTheme().vGap('xl'),
                    FormDropdown(
                      label: 'Gudang',
                      options: gudangOption,
                      onChange: (value) {
                        setState(() {
                          dataBarang['gudang_id'] = value;
                        });
                      },
                      selectedValue: dataBarang['gudang_id'],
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

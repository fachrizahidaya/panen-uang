import 'package:flutter/material.dart';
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
  // ignore: prefer_typing_uninitialized_variables
  final onHandleChangeInput;

  const FormItem({
    super.key,
    this.formData,
    this.editBarang,
    this.onHandleChangeInput,
  });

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
  late List<dynamic> tipeOption = [
    {'value': 'Penambahan', 'label': 'Penambahan'},
    {'value': 'Pengurangan', 'label': 'Pengurangan'}
  ];
  late int stokTersedia = 0;

  Map<String, dynamic> dataBarang = {
    'barang': {'id': '', 'nama': ''},
    'barang_id': '',
    'nama_barang': '',
    'qty': 0,
    'satuan': {'id': '', 'nama': ''},
    'satuan_id': '',
    'nama_satuan': '',
    'gudang': {'id': '', 'nama': ''},
    'gudang_id': '',
    'nama_gudang': '',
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
      await _gudangService.getDataOption();
      setState(() {
        gudangOption = _gudangService.dataListOption;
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

  @override
  void initState() {
    super.initState();
    _fetchItemOption();
    _fetchWarehouseOption();

    if (widget.editBarang != null) {
      setState(() {
        dataBarang = widget.editBarang;
        _fetchFilterItem(dataBarang['barang_id'].toString());
        _qtyController.text = dataBarang['qty'].toString();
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
            selected: dataBarang['barang']['id'].toString(),
            handleChangeValue: (e) {
              setState(() {
                dataBarang['barang_id'] = e['value'].toString();
                dataBarang['nama_barang'] = e['label'].toString();
                dataBarang['barang']['id'] = e['value'].toString();
                dataBarang['barang']['nama'] = e['label'].toString();
                _fetchFilterItem(e['value'].toString());
              });
            });
      },
    );
  }

  _selectSatuan() {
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
            label: 'Satuan',
            options: satuanBarangOption,
            selected: dataBarang['satuan']['id'].toString(),
            handleChangeValue: (e) {
              setState(() {
                dataBarang['satuan_id'] = e['value'].toString();
                dataBarang['nama_satuan'] = e['label'].toString();
                dataBarang['satuan']['id'] = e['value'].toString();
                dataBarang['satuan']['nama'] = e['label'].toString();
              });
            });
      },
    );
  }

  _selectGudang() {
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
            label: 'Gudang',
            options: gudangOption,
            selected: dataBarang['gudang']['id'].toString(),
            handleChangeValue: (e) {
              setState(() {
                dataBarang['gudang_id'] = e['value'].toString();
                dataBarang['nama_gudang'] = e['label'].toString();
                dataBarang['gudang']['id'] = e['value'].toString();
                dataBarang['gudang']['nama'] = e['label'].toString();
              });
            });
      },
    );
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
                    FormSelect(
                      label: 'Barang',
                      onTap: () => _selectBarang(),
                      selectedLabel: dataBarang['barang']['nama'],
                      selectedValue: dataBarang['barang']['id'],
                      required: true,
                    ),
                    CustomTheme().vGap('xl'),
                    FormDropdown(
                      label: 'Tipe Penyesuaian',
                      options: tipeOption,
                      onChange: (value) {
                        setState(() {
                          dataBarang['tipe'] = value;
                        });
                      },
                      selectedValue: dataBarang['tipe'],
                      req: true,
                    ),
                    CustomTheme().vGap('xl'),
                    FormSelect(
                      label: 'Satuan',
                      onTap: () => _selectSatuan(),
                      selectedLabel: dataBarang['satuan']['nama'],
                      selectedValue: dataBarang['satuan']['id'],
                      required: true,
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
                            dataBarang['total'] =
                                (value * dataBarang['harga_satuan']) -
                                    dataBarang['diskon'];
                            _totalController.text = Helper()
                                .numberFormat(
                                    (value * dataBarang['harga_satuan']) -
                                        dataBarang['diskon'])
                                .toString();
                            _qtyController.text = value.toString();
                          },
                        ),
                      },
                    ),
                    CustomTheme().vGap('xl'),
                    FormSelect(
                      label: 'Gudang',
                      onTap: () => _selectGudang(),
                      selectedLabel: dataBarang['gudang']['nama'],
                      selectedValue: dataBarang['gudang']['id'],
                      required: true,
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

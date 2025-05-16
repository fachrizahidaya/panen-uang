import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/form/form_input_number.dart';
import 'package:panen_uang_app/components/form/form_select.dart';
import 'package:panen_uang_app/components/form/select_dialog.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/models/persediaan/unit.dart';

class FormSupplySales extends StatefulWidget {
  // ignore: prefer_typing_uninitialized_variables
  final formData;
  // ignore: prefer_typing_uninitialized_variables
  final onHandleChangeInput;

  const FormSupplySales({super.key, this.formData, this.onHandleChangeInput});

  @override
  State<FormSupplySales> createState() => _FormSupplySalesState();
}

class _FormSupplySalesState extends State<FormSupplySales> {
  final GlobalKey<FormState> _formJualPersediaanKey = GlobalKey();

  final UnitService _unitService = UnitService();
  final TextEditingController _hargaSetoranController = TextEditingController();
  final TextEditingController _konversiController = TextEditingController();

  late List<dynamic> satuanOption = [];

  Map<String, dynamic> dataJualPersediaan = {
    'satuan': {'id': '', 'nama': ''},
    'satuan_id': '',
    'nama_satuan': '',
    'harga_satuan': 0,
    'konversi': ''
  };

  Future<void> _fetchSatuanOption() async {
    try {
      await _unitService.fetchOption(isInitialLoad: true);
      setState(() {
        satuanOption = _unitService.listOption;
      });
    } catch (e) {
      throw Exception("Error fetching satuan option: $e");
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchSatuanOption();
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
            options: satuanOption,
            selected:
                // dataJualPersediaan['satuan_id'] != null
                // ?
                dataJualPersediaan['satuan_id'].toString()
            // dataJualPersediaan['satuan']['id'].toString()
            // : widget.formData['satuan']['id'].toString()
            ,
            handleChangeValue: (e) {
              setState(() {
                // widget.formData['satuan_id'] = e['value'].toString();
                // widget.formData['nama_satuan'] = e['label'].toString();
                // widget.formData['satuan']['id'] = e['value'].toString();
                // widget.formData['satuan']['nama'] = e['label'].toString();
                dataJualPersediaan['satuan_id'] = e['value'].toString();
                dataJualPersediaan['nama_satuan'] = e['label'].toString();
                dataJualPersediaan['satuan']['id'] = e['value'].toString();
                dataJualPersediaan['satuan']['nama'] = e['label'].toString();
              });
            });
      },
    );
  }

  Future<void> _submit() async {
    if (_formJualPersediaanKey.currentState!.validate()) {
      _formJualPersediaanKey.currentState?.save();
      Navigator.pop(context, dataJualPersediaan);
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
                      'Tambah Satuan Jual & Persediaan',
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
              key: _formJualPersediaanKey,
              child: Container(
                padding:
                    const EdgeInsets.only(left: 16, right: 16, bottom: 16.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FormSelect(
                      label: 'Satuan',
                      onTap: () => _selectSatuan(),
                      selectedLabel: dataJualPersediaan['nama_satuan'] ??
                          dataJualPersediaan['satuan']['nama']
                      // ??
                      // widget.formData['satuan_id'].toString()
                      ,
                      selectedValue: dataJualPersediaan['satuan_id'] ??
                          dataJualPersediaan['satuan']['id']
                      // ??
                      // widget.formData['nama_satuan'].toString()
                      ,
                      required: true,
                    ),
                    // FormDropdown(
                    //   label: 'Satuan',
                    //   options: satuanOption,
                    //   onChange: (value) {
                    //     setState(() {
                    //       dataJualPersediaan['satuan_id'] = value;
                    //       dataJualPersediaan['satuan']['id'] = value;
                    //     });
                    //   },
                    //   selectedValue: dataJualPersediaan['satuan_id'],
                    //   req: true,
                    // ),
                    CustomTheme().vGap('xl'),
                    FormInputNumber(
                      formController: _hargaSetoranController,
                      label: 'Harga Setoran',
                      required: true,
                      fieldName: 'harga_satuan',
                      onChange: (value) => {
                        setState(() {
                          dataJualPersediaan['harga_satuan'] = value;
                        })
                      },
                    ),
                    CustomTheme().vGap('xl'),
                    // FormInputText(
                    //     formController: _konversiController,
                    //     label: 'Konversi',
                    //     fieldName: 'konversi',
                    //     onChange: (value) => {}),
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

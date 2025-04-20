import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/dataview/view_text.dart';
import 'package:panen_uang_app/components/form/form_input_number.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/helpers/helper.dart';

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
  final TextEditingController _paymentController = TextEditingController();
  final TextEditingController _diskonController = TextEditingController();
  final TextEditingController _terutangController = TextEditingController();
  final TextEditingController _totalController = TextEditingController();

  Map<String, dynamic> dataBarang = {
    'barang': {'id': null, 'nama': ''},
    'referensi_dari': '',
    'penjualan_id': null,
    'penjualan': '',
    'jumlah_terutang': 0,
    'jumlah_pembayaran': 0,
    'total_pembayaran': 0,
    'nomor': '',
    'diskon': 0,
    'total': 0,
    'subtotal': 0,
    'tanggal': '',
    'penjualan_dibayar': 0,
  };

  void _updateDiskon() {
    double pembayaran = double.tryParse(_paymentController.text) ?? 0;
    double diskon = double.tryParse(_diskonController.text) ?? 0;

    // Ensure that diskon is not greater than pembayaran
    if (diskon > pembayaran) {
      diskon = pembayaran;
      _diskonController.text = diskon.toString();
    }

    int total = (pembayaran - diskon).floor();

    // Update the total and dataBarang state
    _totalController.text = total.toString();
    dataBarang['total_pembayaran'] = total;
    setState(() {});
  }

  @override
  void initState() {
    super.initState();
    _initializeForm();

    if (widget.editBarang != null) {
      dataBarang = widget.editBarang;
      _terutangController.text = dataBarang['total_pembayaran'].toString();
      _paymentController.text = dataBarang['total_pembayaran'].toString();
      _diskonController.text = dataBarang['diskon'].toString();
      setState(() {});
    }
  }

  Future<void> _initializeForm() async {
    if (widget.editBarang != null) {
      dataBarang = widget.editBarang;
      _terutangController.text = dataBarang['jumlah_terutang'].toString();
      _paymentController.text = dataBarang['total_pembayaran'].toString();
      _diskonController.text = dataBarang['diskon'].toString();
      _updateDiskon();
      setState(() {});
    }
  }

  Future<void> _submit() async {
    if (_formBarangKey.currentState!.validate()) {
      _formBarangKey.currentState?.save();
      // widget.onHandleChangeInput(
      //     'total_pembayaran', dataBarang['total_pembayaran']);
      _terutangController.text = dataBarang['jumlah_terutang'].toString();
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
                      'Edit Faktur',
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
                    Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ViewText(
                          viewLabel: 'No. Penjualan',
                          viewValue: widget.editBarang['nomor'],
                        ),
                        CustomTheme().vGap('xl'),
                        ViewText(
                            viewLabel: 'Tanggal Faktur',
                            viewValue: Helper().dateConvert(
                                DateTime.parse(widget.editBarang['tanggal']))),
                        CustomTheme().vGap('xl'),
                        FormInputNumber(
                          formController: _terutangController,
                          label: 'Terutang',
                          required: false,
                          fieldName: 'jumlah_terutang',
                          onChange: (value) => {},
                          disabled: true,
                        ),
                        CustomTheme().vGap('xl'),
                        // FormInputNumber(
                        //   formController: _paymentController,
                        //   label: 'Jumlah Pembayaran',
                        //   required: true,
                        //   fieldName: 'total_pembayaran',
                        //   onChange: (value) => {
                        //     setState(
                        //       () {
                        //         _paymentController.text = value.toString();
                        //         dataBarang['total_pembayaran'] = value;
                        //         _updateDiskon();
                        //       },
                        //     ),
                        //   },
                        // ),
                        FormInputNumber(
                          formController: _totalController,
                          label: 'Jumlah Pembayaran',
                          required: false,
                          fieldName: 'total_pembayaran',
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
                                _diskonController.text = value.toString();
                                dataBarang['diskon'] = value;
                                _updateDiskon();
                              },
                            ),
                          },
                        ),
                        CustomTheme().vGap('xl'),
                        FormInputNumber(
                          formController: _totalController,
                          label: 'Total Pembayaran',
                          required: false,
                          fieldName: 'total_pembayaran',
                          onChange: (value) => {},
                          disabled: true,
                        ),
                      ],
                    )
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

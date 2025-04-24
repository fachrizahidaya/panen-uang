import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/dataview/view_text.dart';
import 'package:panen_uang_app/components/form/form_input_number.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/helpers/helper.dart';

class FormItem extends StatefulWidget {
  // ignore: prefer_typing_uninitialized_variables
  final formData;
  // ignore: prefer_typing_uninitialized_variables
  final editBarang;
  // ignore: prefer_typing_uninitialized_variables
  final onHandleChangeInput;
  // ignore: prefer_typing_uninitialized_variables
  final hitungTotal;

  const FormItem(
      {super.key,
      this.editBarang,
      this.formData,
      this.onHandleChangeInput,
      this.hitungTotal});

  @override
  State<FormItem> createState() => _FormItemState();
}

class _FormItemState extends State<FormItem> {
  final GlobalKey<FormState> _formBarangKey = GlobalKey();
  final TextEditingController _paymentController = TextEditingController();
  final TextEditingController _diskonController = TextEditingController();
  final TextEditingController _terutangController = TextEditingController();
  final TextEditingController _totalController = TextEditingController();

  Map<String, dynamic> dataBarang = {
    'faktur': {'id': null, 'nama': ''},
    'referensi_dari': '',
    'faktur_pembelian_id': null,
    'faktur_pembelian_barang_id': null,
    'faktur_pembelian': '',
    'jumlah_terutang': 0,
    'jumlah_pembayaran': 0,
    'total_pembayaran': 0,
    'nomor': '',
    'diskon': 0,
    'total': 0,
    'subtotal': 0,
    'tanggal': ''
  };

  void _updateTotalPembayaran() {
    double pembayaran = double.tryParse(_paymentController.text) ?? 0;
    double diskon = double.tryParse(_diskonController.text) ?? 0;
    int total = (pembayaran - diskon).floor();

    // update UI and dataBarang
    _totalController.text =
        total.toString(); // or `.toString()` if you prefer full decimals
    dataBarang['total_pembayaran'] = total;
  }

  @override
  void initState() {
    super.initState();
    _initializeForm();

    if (widget.editBarang != null) {
      dataBarang = widget.editBarang;
      _terutangController.text = dataBarang['jumlah_terutang'].toString();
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
      _updateTotalPembayaran();
      setState(() {});
    }
  }

  Future<void> _submit() async {
    if (_formBarangKey.currentState!.validate()) {
      _formBarangKey.currentState?.save();
      widget.onHandleChangeInput(
          'jumlah_pembayaran', dataBarang['jumlah_pembayaran']);
      widget.onHandleChangeInput(
          'total_pembayaran', dataBarang['total_pembayaran']);
      widget.onHandleChangeInput('subtotal', dataBarang['subtotal']);
      widget.onHandleChangeInput('total', dataBarang['total']);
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
                          viewLabel: 'No. Faktur',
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
                        FormInputNumber(
                          formController: _paymentController,
                          label: 'Jumlah Pembayaran',
                          required: true,
                          fieldName: 'total_pembayaran',
                          onChange: (value) => {
                            setState(
                              () {
                                _paymentController.text = value.toString();
                                dataBarang['total_pembayaran'] = value;
                                _updateTotalPembayaran();
                              },
                            ),
                          },
                        ),
                        CustomTheme().vGap('xl'),
                        FormInputNumber(
                          formController: _diskonController,
                          label: 'Diskon',
                          required: true,
                          fieldName: 'diskon',
                          onChange: (value) => {
                            setState(
                              () {
                                _diskonController.text = value.toString();
                                dataBarang['diskon'] = value;
                                _updateTotalPembayaran();
                              },
                            ),
                          },
                        ),
                        CustomTheme().vGap('xl'),
                        FormInputNumber(
                          formController: _totalController,
                          label: 'Total Pembayaran',
                          required: true,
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

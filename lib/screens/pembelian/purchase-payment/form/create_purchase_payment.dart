import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:panen_uang_app/components/popup/error_popup.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/helpers/helper.dart';
import 'package:panen_uang_app/models/pembelian/purchase_payment_provider.dart';
import 'package:panen_uang_app/screens/pembelian/purchase-payment/form/tab_information.dart';
import 'package:panen_uang_app/screens/pembelian/purchase-payment/form/tab_item.dart';
import 'package:provider/provider.dart';

class CreatePurchasePaymentScreen extends StatefulWidget {
  const CreatePurchasePaymentScreen({super.key});

  @override
  State<CreatePurchasePaymentScreen> createState() =>
      _CreatePurchasePaymentScreenState();
}

class _CreatePurchasePaymentScreenState
    extends State<CreatePurchasePaymentScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey();
  final List<dynamic> _arrItem = [];

  final Map<String, dynamic> _formData = {
    'tanggal': DateFormat('yyyy-MM-dd').format(DateTime.now()),
    'notes': '',
    'nomor': '',
    'metode_bayar_id': null,
    'pemasok_id': null,
    'faktur_dibayar': 0,
    'diskon': 0,
    'jumlah_pembayaran': 0,
    'faktur': [],
  };

  void onHandleChangeInput(fieldName, value) {
    setState(() {
      _formData[fieldName] = value;
      print('$_formData');
    });
  }

  Future<void> _submit() async {
    try {
      // if (_arrItem.isNotEmpty) {
      if (_formKey.currentState!.validate()) {
        _formKey.currentState?.save();
        _formData['faktur'] = _arrItem;

        await Provider.of<PurchasePaymentProviderService>(context,
                listen: false)
            .addPurchasePayment(_formData);

        // ignore: use_build_context_synchronously
        Navigator.pop(context, true);
      }
      // }
      // else {
      //   showDialog(
      //     context: context,
      //     builder: (context) {
      //       return const ErrorPopup(message: "Barang wajib diisi!");
      //     },
      //   );
      // }
    } catch (e) {
      // ignore: use_build_context_synchronously
      Navigator.pop(context);
      // ignore: use_build_context_synchronously
      showDialog(
        // ignore: use_build_context_synchronously
        context: context,
        builder: (context) {
          return ErrorPopup(message: e.toString());
        },
      );
    }
  }

  void hitungTotal() {
    setState(() {
      num subtotal = 0;
      num diskon = 0;
      num total = 0;

      for (var item in _arrItem) {
        subtotal += item['qty'] * item['harga_satuan'];
        diskon += item['diskon'];
        total += item['total'];
      }

      _formData['subtotal'] = subtotal;
      _formData['diskon'] = diskon;
      _formData['total'] = total;
    });
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.chevron_left),
          ),
          title: const Text('Tambah Pembayaran Pembelian'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Informasi Umum'),
              Tab(text: 'Data Faktur'),
            ],
            labelStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.w400),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(
                right: 16,
              ),
              child: GestureDetector(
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
            ),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: Form(
                key: _formKey,
                child: TabBarView(
                  children: [
                    TabInformation(
                        formData: _formData,
                        onHandleChangeInput: onHandleChangeInput),
                    TabItem(
                      arrItem: _arrItem,
                      formData: _formData,
                      onHandleChangeInput: onHandleChangeInput,
                      hitungTotal: hitungTotal,
                    ),
                  ],
                ),
              ),
            ),
            Container(
              color: Colors.white,
              width: double.maxFinite,
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Jumlah Pembayaran',
                        style: TextStyle(
                          fontSize: CustomTheme().fontSize('lg'),
                          fontWeight: CustomTheme().fontWeight('semibold'),
                        ),
                      ),
                      Text(
                        Helper().currencyFormat(
                            _formData['jumlah_pembayaran'] ?? 0),
                        style: TextStyle(
                          fontSize: CustomTheme().fontSize('lg'),
                          fontWeight: CustomTheme().fontWeight('semibold'),
                        ),
                      ),
                    ],
                  ),
                  CustomTheme().vGap('sm'),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Diskon',
                        style: TextStyle(
                          fontSize: CustomTheme().fontSize('lg'),
                          fontWeight: CustomTheme().fontWeight('semibold'),
                        ),
                      ),
                      Text(
                        Helper().currencyFormat(_formData['diskon']),
                        style: TextStyle(
                          fontSize: CustomTheme().fontSize('lg'),
                          fontWeight: CustomTheme().fontWeight('semibold'),
                        ),
                      ),
                    ],
                  ),
                  CustomTheme().vGap('sm'),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Faktur Dibayar',
                        style: TextStyle(
                          fontSize: CustomTheme().fontSize('lg'),
                          fontWeight: CustomTheme().fontWeight('semibold'),
                        ),
                      ),
                      Text(
                        Helper()
                            .currencyFormat(_formData['faktur_dibayar'] ?? 0),
                        style: TextStyle(
                          fontSize: CustomTheme().fontSize('lg'),
                          fontWeight: CustomTheme().fontWeight('semibold'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

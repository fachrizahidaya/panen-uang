import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:panen_uang_app/components/popup/error_popup.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/helpers/helper.dart';
import 'package:panen_uang_app/models/penjualan/terima_penjualan.dart';
import 'package:panen_uang_app/screens/penjualan/terima_penjualan/form/tab_form_info.dart';
import 'package:panen_uang_app/screens/penjualan/terima_penjualan/form/tab_form_penjualan.dart';
import 'package:provider/provider.dart';

class CreateTerimaPenjualanScreen extends StatefulWidget {
  const CreateTerimaPenjualanScreen({super.key});

  @override
  State<CreateTerimaPenjualanScreen> createState() =>
      _CreateTerimaPenjualanScreenState();
}

class _CreateTerimaPenjualanScreenState
    extends State<CreateTerimaPenjualanScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey();
  late final List<dynamic> _arrPenjualan = [];

  final Map<String, dynamic> _formData = {
    'tanggal': DateFormat('yyyy-MM-dd').format(DateTime.now()),
    'metode_bayar_id': null,
    'pasgat_id': null,
    'nama_pasgat': '',
    'notes': '',
    'jumlah_pembayaran': 0,
    'penjualan_dibayar': 0,
    'diskon': 0,
    'detail': [],
  };

  void onHandleChangeInput(fieldName, value) {
    setState(() {
      _formData[fieldName] = value;
    });
  }

  Future<void> _submit() async {
    try {
      if (_arrPenjualan.isNotEmpty) {
        if (_formKey.currentState!.validate()) {
          _formKey.currentState?.save();
          _formData['detail'] = _arrPenjualan;

          await Provider.of<TerimaPenjualanService>(context, listen: false)
              .create(_formData);

          // ignore: use_build_context_synchronously
          Navigator.pop(context, true);
        }
      } else {
        showDialog(
          context: context,
          builder: (context) {
            return const ErrorPopup(message: "Penjualan wajib diisi!");
          },
        );
      }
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
      // num subtotal = 0;
      num diskon = 0;
      num total = 0;

      // Check if diskon has changed
      if (_formData['diskon'] != 0) {
        // Only recalculate when discount is non-zero
        for (var item in _arrPenjualan) {
          // subtotal += item['total_pembayaran'];
          diskon += item['diskon'];
          total += item['total_pembayaran'];
        }
      } else {
        // When discount is 0, just sum the total_pembayaran without discount
        for (var item in _arrPenjualan) {
          total += item['total_pembayaran'];
        }
      }

      _formData['total_pembayaran'] = total;
      _formData['diskon'] = diskon;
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
          title: const Text('Tambah Terima Setoran'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Informasi Umum'),
              Tab(text: 'Data Penjualan'),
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
                    TabFormInfo(
                        formData: _formData,
                        arrPenjualan: _arrPenjualan,
                        onHandleChangeInput: onHandleChangeInput),
                    TabFormPenjualan(
                      formData: _formData,
                      arrPenjualan: _arrPenjualan,
                      hitungTotal: hitungTotal,
                      onHandleChangeInput: onHandleChangeInput,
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
                        'Penjualan Dibayar',
                        style: TextStyle(
                          fontSize: CustomTheme().fontSize('lg'),
                          fontWeight: CustomTheme().fontWeight('semibold'),
                        ),
                      ),
                      Text(
                        Helper()
                            .currencyFormat(_formData['total_pembayaran'] ?? 0),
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
                        'Jumlah Pembayaran',
                        style: TextStyle(
                          fontSize: CustomTheme().fontSize('lg'),
                          fontWeight: CustomTheme().fontWeight('semibold'),
                        ),
                      ),
                      Text(
                        Helper()
                            .currencyFormat(_formData['total_pembayaran'] ?? 0),
                        style: TextStyle(
                          fontSize: CustomTheme().fontSize('lg'),
                          fontWeight: CustomTheme().fontWeight('semibold'),
                        ),
                      ),
                    ],
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

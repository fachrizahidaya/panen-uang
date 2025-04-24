import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:panen_uang_app/components/popup/error_popup.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/helpers/helper.dart';
import 'package:panen_uang_app/models/penjualan/permintaan_tutup_buku.dart';
import 'package:panen_uang_app/screens/penjualan/permintaan_tutup_buku/form/tab_form_info.dart';
import 'package:panen_uang_app/screens/penjualan/permintaan_tutup_buku/form/tab_form_penjualan.dart';
import 'package:provider/provider.dart';

class CreatePermintaanTutupBukuScreen extends StatefulWidget {
  const CreatePermintaanTutupBukuScreen({super.key});

  @override
  State<CreatePermintaanTutupBukuScreen> createState() =>
      _CreatePermintaanTutupBukuScreenState();
}

class _CreatePermintaanTutupBukuScreenState
    extends State<CreatePermintaanTutupBukuScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey();
  late final List<dynamic> _arrPenjualan = [];

  final Map<String, dynamic> _formData = {
    'tanggal': DateFormat('yyyy-MM-dd').format(DateTime.now()),
    'catatan': '',
    'total_penjualan': 0,
    'penjualan': [],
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
          _formData['penjualan'] = _arrPenjualan;

          await Provider.of<PermintaanTutupBukuService>(context, listen: false)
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
      num total = 0;
      // widget.arrBarang.forEach((item, value) {
      //       subtotal += item['subtotal'],
      //       diskon += item['diskon'],
      //       total += item['total'],
      //     });

      // for (int i = 0; i < widget.arrBarang.length; i++) {

      // subtotal += widget.arrBarang[i]['subtotal'];
      // }

      for (var item in _arrPenjualan) {
        total += item['total'];
      }

      _formData['total'] += total;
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
          title: const Text('Tambah Permintaan Tutup Buku'),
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
                        onHandleChangeInput: onHandleChangeInput),
                    TabFormPenjualan(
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
                        'Total Penjualan',
                        style: TextStyle(
                          fontSize: CustomTheme().fontSize('lg'),
                          fontWeight: CustomTheme().fontWeight('semibold'),
                        ),
                      ),
                      Text(
                        Helper().currencyFormat(_formData['total'] ?? 0),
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

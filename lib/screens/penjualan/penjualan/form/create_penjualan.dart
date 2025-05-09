import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:panen_uang_app/components/popup/error_popup.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/helpers/helper.dart';
import 'package:panen_uang_app/models/penjualan/penjualan.dart';
import 'package:panen_uang_app/screens/penjualan/penjualan/form/tab_form_barang.dart';
import 'package:panen_uang_app/screens/penjualan/penjualan/form/tab_form_info.dart';
import 'package:provider/provider.dart';

class CreatePenjualanScreen extends StatefulWidget {
  final Map<String, dynamic>? existingData; // <-- to detect edit mode

  const CreatePenjualanScreen({super.key, this.existingData});

  @override
  State<CreatePenjualanScreen> createState() => _CreatePenjualanScreenState();
}

class _CreatePenjualanScreenState extends State<CreatePenjualanScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey();
  // final PenjualanService _penjualanService = PenjualanService();
  List<dynamic> _arrBarang = [];

  final Map<String, dynamic> _formData = {
    'tanggal': DateFormat('yyyy-MM-dd').format(DateTime.now()),
    'catatan': '',
    'subtotal': 0,
    'diskon': 0,
    'total': 0,
    'barang': [],
  };

  void onHandleChangeInput(fieldName, value) {
    setState(() {
      _formData[fieldName] = value;
    });
  }

  Future<void> _submit() async {
    try {
      if (_arrBarang.isNotEmpty) {
        if (_formKey.currentState!.validate()) {
          _formKey.currentState?.save();
          _formData['barang'] = _arrBarang;

          final provider =
              Provider.of<PenjualanService>(context, listen: false);

          if (widget.existingData != null) {
            // UPDATE
            await provider.updatePenjualan(
                widget.existingData!['id'], _formData);
          } else {
            // CREATE
            await provider.addPenjualan(_formData);
          }

          // ignore: use_build_context_synchronously
          Navigator.pop(context, true);
        }
      } else {
        showDialog(
          context: context,
          builder: (context) {
            return const ErrorPopup(message: "Barang wajib diisi!");
          },
        );
      }
    } catch (e) {
      // ignore: use_build_context_synchronously
      Navigator.pop(context);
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
      // widget.arrBarang.forEach((item, value) {
      //       subtotal += item['subtotal'],
      //       diskon += item['diskon'],
      //       total += item['total'],
      //     });

      // for (int i = 0; i < widget.arrBarang.length; i++) {

      // subtotal += widget.arrBarang[i]['subtotal'];
      // }

      for (var item in _arrBarang) {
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
  void initState() {
    super.initState();
    if (widget.existingData != null) {
      _formData['tanggal'] = widget.existingData!['tanggal'] ?? '';
      _formData['subtotal'] = widget.existingData!['subtotal'] ?? '';
      _formData['diskon'] = widget.existingData!['diskon'] ?? '';
      _formData['total'] = widget.existingData!['total'] ?? '';
      _formData['notes'] = widget.existingData!['notes'] ?? '';
      _formData['pasgat_id'] = widget.existingData!['pasgat_id'];
      _arrBarang = List.from(widget.existingData!['penjualan_barang'] ?? []);
    } else {
      _formData['tanggal'] =
          DateFormat('yyyy-MM-dd').format(DateTime.now()); // default
      _arrBarang = [];
    }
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
          title: const Text('Tambah Penjualan'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Informasi Umum'),
              Tab(text: 'Data Barang'),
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
                    TabFormBarang(
                      formData: _formData,
                      arrBarang: _arrBarang,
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
                        'Subtotal',
                        style: TextStyle(
                          fontSize: CustomTheme().fontSize('lg'),
                          fontWeight: CustomTheme().fontWeight('semibold'),
                        ),
                      ),
                      Text(
                        Helper().currencyFormat(_formData['subtotal'] ?? 0),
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
                        'Total',
                        style: TextStyle(
                          fontSize: CustomTheme().fontSize('lg'),
                          fontWeight: CustomTheme().fontWeight('semibold'),
                        ),
                      ),
                      Text(
                        Helper().currencyFormat(_formData['total']),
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

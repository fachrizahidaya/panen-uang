import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:panen_uang_app/components/popup/error_popup.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/helpers/helper.dart';
import 'package:panen_uang_app/models/pembelian/purchase_order_provider.dart';
import 'package:panen_uang_app/screens/pembelian/purchase-order/form/tab_information.dart';
import 'package:panen_uang_app/screens/pembelian/purchase-order/form/tab_item.dart';
import 'package:provider/provider.dart';

class CreatePurchaseOrderScreen extends StatefulWidget {
  final Map<String, dynamic>? existingData; // <-- to detect edit mode

  const CreatePurchaseOrderScreen({super.key, this.existingData});

  @override
  State<CreatePurchaseOrderScreen> createState() =>
      _CreatePurchaseOrderScreenState();
}

class _CreatePurchaseOrderScreenState extends State<CreatePurchaseOrderScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey();
  List<dynamic> _arrItem = [];

  final Map<String, dynamic> _formData = {
    'tanggal': DateFormat('yyyy-MM-dd').format(DateTime.now()),
    'tanggal_pengiriman': DateFormat('yyyy-MM-dd').format(DateTime.now()),
    'alamat_pengiriman': '',
    'notes': '',
    'jatuh_tempo': DateFormat('yyyy-MM-dd').format(DateTime.now()),
    'pemasok_id': null,
    'kurir_id': null,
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

  @override
  void initState() {
    super.initState();
    if (widget.existingData != null) {
      _formData['pemasok_id'] = widget.existingData!['pemasok_id'] ?? '';
      _formData['tanggal'] = widget.existingData!['tanggal'] ?? '';
      _formData['tanggal_pengiriman'] =
          widget.existingData!['tanggal_pengiriman'] ?? '';
      _formData['alamat_pengiriman'] =
          widget.existingData!['alamat_pengiriman'] ?? '';
      _formData['notes'] = widget.existingData!['notes'] ?? '';
      _formData['subtotal'] = widget.existingData!['subtotal'] ?? '';
      _formData['diskon'] = widget.existingData!['diskon'] ?? '';
      _formData['total'] = widget.existingData!['total'] ?? '';
      _arrItem =
          List.from(widget.existingData!['pesanan_pembelian_barang'] ?? []);
    } else {
      _formData['tanggal'] =
          DateFormat('yyyy-MM-dd').format(DateTime.now()); // default
      _arrItem = [];
    }
  }

  Future<void> _submit() async {
    try {
      if (_arrItem.isNotEmpty) {
        if (_formKey.currentState!.validate()) {
          _formKey.currentState?.save();
          _formData['barang'] = _arrItem;

          final provider =
              Provider.of<PurchaseOrderProviderService>(context, listen: false);

          if (widget.existingData != null) {
            // UPDATE
            await provider.updatePurchase(
                widget.existingData!['id'], _formData);
          } else {
            // CREATE
            await provider.addPurchase(_formData);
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

  void onItemListChanged(List<dynamic> newItems) {
    setState(() {
      _arrItem = newItems;
      hitungTotal(); // always recalculate when item list changes
    });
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
          title: const Text('Tambah Pesanan Pembelian'),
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
                    TabInformation(
                        formData: _formData,
                        onHandleChangeInput: onHandleChangeInput),
                    TabItem(
                        arrItem: _arrItem,
                        formData: _formData,
                        hitungTotal: hitungTotal,
                        onHandleChangeInput: onHandleChangeInput,
                        onItemListChanged: onItemListChanged),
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

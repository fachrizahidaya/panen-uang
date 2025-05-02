import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/popup/error_popup.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/models/persediaan/item.dart';
import 'package:panen_uang_app/models/persediaan/item_provider.dart';
import 'package:panen_uang_app/screens/persediaan/item/form/tab_information.dart';
import 'package:panen_uang_app/screens/persediaan/item/form/tab_purchase.dart';
import 'package:panen_uang_app/screens/persediaan/item/form/tab_supply_sales.dart';
import 'package:provider/provider.dart';

class CreateItemScreen extends StatefulWidget {
  final Map<String, dynamic>? existingData; // <-- to detect edit mode

  const CreateItemScreen({super.key, this.existingData});

  @override
  State<CreateItemScreen> createState() => _CreateItemScreenState();
}

class _CreateItemScreenState extends State<CreateItemScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey();
  late List<dynamic> _arrItem = [];

  final Map<String, dynamic> _formData = {
    'nama': '',
    'kategori_barang_id': '',
    'sku': '',
    'barcode': '',
    'satuan_beli_id': '',
    'harga_beli': '',
    'min_stok': '',
    'satuan_barang': [],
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
      print('e: ${widget.existingData}');
      _formData['nama'] = widget.existingData!['nama'] ?? '';
      _formData['sku'] = widget.existingData!['sku'] ?? '';
      _formData['barcode'] = widget.existingData!['barcode'] ?? '';
      _formData['harga_beli'] = widget.existingData!['harga_beli'] ?? '';
      _formData['min_stok'] = widget.existingData!['min_stok'] ?? '';
      _formData['kategori_barang_id'] =
          widget.existingData!['kategori_barang_id'];
      _formData['satuan_beli_id'] = widget.existingData!['satuan_beli_id'];
      _arrItem = List.from(widget.existingData!['satuan_barang'] ?? []);
    } else {
      _arrItem = [];
    }
  }

  Future<void> _submit() async {
    try {
      if (_arrItem.isNotEmpty) {
        if (_formKey.currentState!.validate()) {
          _formKey.currentState?.save();
          _formData['satuan_barang'] = _arrItem;

          final provider = Provider.of<ItemService>(context, listen: false);
          await Provider.of<ItemProviderService>(context, listen: false)
              .addItem(_formData);

          if (widget.existingData != null) {
            // UPDATE
            await provider.updateItem(widget.existingData!['id'], _formData);
          } else {
            // CREATE
            await provider.addItem(_formData);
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

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.chevron_left),
          ),
          title: const Text('Tambah Permintaan Barang'),
          bottom: const TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(text: 'Informasi'),
              Tab(text: 'Informasi Beli'),
              Tab(text: 'Pembelian & Persediaan'),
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
        body: Form(
          key: _formKey,
          child: TabBarView(
            children: [
              TabInformation(
                formData: _formData,
                onHandleChangeInput: onHandleChangeInput,
              ),
              TabPurchase(
                  formData: _formData,
                  onHandleChangeInput: onHandleChangeInput),
              TabSupplySales(arrItem: _arrItem)
            ],
          ),
        ),
      ),
    );
  }
}

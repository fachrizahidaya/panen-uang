import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:panen_uang_app/components/popup/error_popup.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/models/distribusi-kopasgat/kopasgat_distribution_provider.dart';
import 'package:panen_uang_app/screens/distribusi-kopasgat/request-item/form/tab_information.dart';
import 'package:panen_uang_app/screens/distribusi-kopasgat/request-item/form/tab_item.dart';
import 'package:provider/provider.dart';

class CreateRequestItemScreen extends StatefulWidget {
  final Map<String, dynamic>? existingData; // <-- to detect edit mode

  const CreateRequestItemScreen({super.key, this.existingData});

  @override
  State<CreateRequestItemScreen> createState() =>
      _CreateRequestItemScreenState();
}

class _CreateRequestItemScreenState extends State<CreateRequestItemScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey();
  List<dynamic> _arrItem = [];

  final Map<String, dynamic> _formData = {
    'tanggal': DateFormat('yyyy-MM-dd').format(DateTime.now()),
    'alamat_pengiriman': '',
    'notes': '',
    'barang': [],
    'kurir_id': null,
    'kopasgat_id': null,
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
      _formData['tanggal'] = widget.existingData!['tanggal'] ?? '';
      _formData['alamat_pengiriman'] =
          widget.existingData!['alamat_pengiriman'] ?? '';
      _formData['notes'] = widget.existingData!['notes'] ?? '';
      _formData['kurir_id'] = widget.existingData!['kurir_id'];
      _formData['kopasgat_id'] = widget.existingData!['kopasgat_id'];
      _arrItem = List.from(
          widget.existingData!['permintaan_barang_kopasgat_detail'] ?? []);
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
              Provider.of<KopasgatDistributionProvider>(context, listen: false);

          if (widget.existingData != null) {
            // UPDATE
            await provider.update(
              '/permintaan-barang-kopasgat',
              widget.existingData!['id'], // or your id field name
              _formData,
            );
          } else {
            // CREATE
            await provider.create('/permintaan-barang-kopasgat', _formData);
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
          title: const Text('Tambah Permintaan Barang'),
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
        body: Form(
          key: _formKey,
          child: TabBarView(
            children: [
              TabInformation(
                formData: _formData,
                onHandleChangeInput: onHandleChangeInput,
              ),
              TabItem(
                arrItem: _arrItem,
                formData: _formData,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

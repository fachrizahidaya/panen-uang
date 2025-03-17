import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:panen_uang_app/components/popup/error_popup.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/models/distribusi-kopasgat/kopasgat_distribution_provider.dart';
import 'package:panen_uang_app/models/master-data/courier.dart';
import 'package:panen_uang_app/models/master-data/kopasgat.dart';
import 'package:panen_uang_app/screens/distribusi-kopasgat/return-item/form/tab_information.dart';
import 'package:panen_uang_app/screens/distribusi-kopasgat/return-item/form/tab_item.dart';
import 'package:provider/provider.dart';

class CreateReturnItemScreen extends StatefulWidget {
  const CreateReturnItemScreen({super.key});

  @override
  State<CreateReturnItemScreen> createState() => _CreateReturnItemScreenState();
}

class _CreateReturnItemScreenState extends State<CreateReturnItemScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey();
  late final List<dynamic> _arrItem = [];
  late List<dynamic> kopasgatOption = [];
  late List<dynamic> kurirOption = [];

  final Map<String, dynamic> _formData = {
    'tanggal': DateFormat('yyyy-MM-dd').format(DateTime.now()),
    'kopasgat_id': null,
    'kurir_id': null,
    'alamat_pengiriman': '',
    'notes': '',
    'barang': [],
    'user_id': null,
    'nama_kopasgat': ''
  };

  void onHandleChangeInput(fieldName, value) {
    setState(() {
      _formData[fieldName] = value;
    });
  }

  Future<void> _getDataOptionKopasgat() async {
    await Provider.of<KopasgatService>(context, listen: false).getDataOption();
    final result =
        // ignore: use_build_context_synchronously
        Provider.of<KopasgatService>(context, listen: false).dataListOption;

    setState(() {
      kopasgatOption = result;
    });
  }

  Future<void> _getDataOptionKurir() async {
    await Provider.of<CourierService>(context, listen: false).getDataOption();
    final result =
        // ignore: use_build_context_synchronously
        Provider.of<CourierService>(context, listen: false).dataListOption;

    setState(() {
      kurirOption = result;
    });
  }

  Future<void> _submit() async {
    try {
      if (_formKey.currentState!.validate()) {
        _formKey.currentState?.save();
        if (_arrItem.isNotEmpty) {
          final filtered =
              _arrItem.where((element) => element['gudang_sumber_id'] == null);

          if (filtered.isEmpty) {
            _formData['barang'] = _arrItem;

            await Provider.of<KopasgatDistributionProvider>(context,
                    listen: false)
                .create('/retur-barang-kopasgat', _formData);
            // ignore: use_build_context_synchronously
            Navigator.pop(context, true);
          } else {
            showDialog(
              context: context,
              builder: (context) {
                return const ErrorPopup(
                    message:
                        "Gudang sumber pada barang harus dipilih terlebih dahulu!");
              },
            );
          }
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

  @override
  void initState() {
    super.initState();
    _getDataOptionKopasgat();
    _getDataOptionKurir();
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
          title: const Text('Tambah Retur Barang'),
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
                kurirOption: kurirOption,
                kopasgatOption: kopasgatOption,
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

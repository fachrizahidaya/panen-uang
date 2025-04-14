import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:panen_uang_app/components/popup/error_popup.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/models/distribusi-pasgat/distribusi_pasgat_provider.dart';
import 'package:panen_uang_app/models/master-data/kopasgat.dart';
import 'package:panen_uang_app/models/master-data/pasgat.dart';
import 'package:panen_uang_app/providers/user_provider.dart';
import 'package:panen_uang_app/screens/distribusi-pasgat/permintaan_barang/form/tab_form_barang.dart';
import 'package:panen_uang_app/screens/distribusi-pasgat/permintaan_barang/form/tab_form_info.dart';
import 'package:provider/provider.dart';

class CreatePermintaanBarangPasgatScreen extends StatefulWidget {
  const CreatePermintaanBarangPasgatScreen({super.key});

  @override
  State<CreatePermintaanBarangPasgatScreen> createState() =>
      _CreatePermintaanBarangPasgatScreenState();
}

class _CreatePermintaanBarangPasgatScreenState
    extends State<CreatePermintaanBarangPasgatScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey();
  late final List<dynamic> _arrBarang = [];
  late List<dynamic> dataPasgat = [];
  late List<dynamic> kopasgatOption = [];

  final Map<String, dynamic> _formData = {
    'tanggal': DateFormat('yyyy-MM-dd').format(DateTime.now()),
    'pasgat_id': null,
    'kopasgat_id': null,
    'alamat_pengiriman': '',
    'notes': '',
    'barang': [],
  };

  void onHandleChangeInput(fieldName, value) {
    setState(() {
      _formData[fieldName] = value;
    });
  }

  Future<void> _getDataPasgat() async {
    final authUser = Provider.of<UserProvider>(context, listen: false).user;

    await Provider.of<PasgatService>(context, listen: false)
        .getDataView(authUser?.referenceId.toString());
    // ignore: use_build_context_synchronously
    final result = Provider.of<PasgatService>(context, listen: false).dataView;

    setState(() {
      dataPasgat = result;
    });
  }

  Future<void> _getDataOptionByPasgat() async {
    await Provider.of<KopasgatService>(context, listen: false)
        .getDataOptionByPasgat();
    final result =
        // ignore: use_build_context_synchronously
        Provider.of<KopasgatService>(context, listen: false).dataListOption;

    setState(() {
      kopasgatOption = result;
    });
  }

  Future<void> _submit() async {
    try {
      if (_formKey.currentState!.validate()) {
        _formKey.currentState?.save();
        if (_arrBarang.isNotEmpty) {
          _formData['barang'] = _arrBarang;

          await Provider.of<DistribusiPasgatProvider>(context, listen: false)
              .create('/permintaan-barang-pasgat', _formData);

          // ignore: use_build_context_synchronously
          Navigator.pop(context, true);
        } else {
          showDialog(
            context: context,
            builder: (context) {
              return const ErrorPopup(message: "Barang wajib diisi!");
            },
          );
        }
      } else {
        showDialog(
          context: context,
          builder: (context) {
            return const ErrorPopup(message: "Form belum lengkap!");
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
    _getDataPasgat();
    _getDataOptionByPasgat();

    final authUser = Provider.of<UserProvider>(context, listen: false).user;
    setState(() {
      _formData['pasgat_id'] = authUser?.referenceId;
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
              TabFormInfo(
                formData: _formData,
                kopasgatOption: kopasgatOption,
                onHandleChangeInput: onHandleChangeInput,
              ),
              TabFormBarang(arrBarang: _arrBarang),
            ],
          ),
        ),
      ),
    );
  }
}

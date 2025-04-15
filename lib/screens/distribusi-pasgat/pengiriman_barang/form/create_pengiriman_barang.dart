import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:panen_uang_app/components/popup/error_popup.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/models/distribusi-pasgat/distribusi_pasgat_provider.dart';
import 'package:panen_uang_app/models/master-data/courier.dart';
import 'package:panen_uang_app/models/master-data/pasgat.dart';
import 'package:panen_uang_app/providers/user_provider.dart';
import 'package:panen_uang_app/screens/distribusi-pasgat/pengiriman_barang/form/tab_form_barang.dart';
import 'package:panen_uang_app/screens/distribusi-pasgat/pengiriman_barang/form/tab_form_info.dart';
import 'package:provider/provider.dart';

class CreatePengirimanBarangPasgatScreen extends StatefulWidget {
  const CreatePengirimanBarangPasgatScreen({super.key});

  @override
  State<CreatePengirimanBarangPasgatScreen> createState() =>
      _CreatePengirimanBarangPasgatScreenState();
}

class _CreatePengirimanBarangPasgatScreenState
    extends State<CreatePengirimanBarangPasgatScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey();
  late final List<dynamic> _arrBarang = [];
  late List<dynamic> pasgatOption = [];
  late List<dynamic> kurirOption = [];

  final Map<String, dynamic> _formData = {
    'tanggal': DateFormat('yyyy-MM-dd').format(DateTime.now()),
    'pasgat_id': null,
    'kopasgat_id': null,
    'alamat_pengiriman': '',
    'tanggal_pengiriman': DateFormat('yyyy-MM-dd').format(DateTime.now()),
    'kurir_id': null,
    'notes': '',
    'barang': [],
  };

  void onHandleChangeInput(fieldName, value) {
    setState(() {
      _formData[fieldName] = value;
    });
  }

  Future<void> _getPasgatOptionByKopasgat() async {
    await Provider.of<PasgatService>(context, listen: false)
        .getDataOptionByKopasgat();
    final result =
        // ignore: use_build_context_synchronously
        Provider.of<PasgatService>(context, listen: false).dataListOption;

    setState(() {
      pasgatOption = result;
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
        if (_arrBarang.isNotEmpty) {
          final filtered = _arrBarang
              .where((element) => element['gudang_sumber_id'] == null);

          if (filtered.isEmpty) {
            _formData['barang'] = _arrBarang;

            await Provider.of<DistribusiPasgatProvider>(context, listen: false)
                .create('/pengiriman-barang-pasgat', _formData);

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
    _getPasgatOptionByKopasgat();
    _getDataOptionKurir();

    final authUser = Provider.of<UserProvider>(context, listen: false).user;
    setState(() {
      _formData['kopasgat_id'] = authUser?.referenceId;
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
          title: const Text('Tambah Pengiriman Barang'),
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
                pasgatOption: pasgatOption,
                kurirOption: kurirOption,
                onHandleChangeInput: onHandleChangeInput,
              ),
              TabFormBarang(formData: _formData, arrBarang: _arrBarang),
            ],
          ),
        ),
      ),
    );
  }
}

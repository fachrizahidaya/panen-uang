import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:panen_uang_app/components/popup/error_popup.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/models/persediaan/supply_adjustment_provider.dart';
import 'package:panen_uang_app/screens/persediaan/supply-adjustment/form/tab_information.dart';
import 'package:panen_uang_app/screens/persediaan/supply-adjustment/form/tab_item.dart';
import 'package:provider/provider.dart';

class CreateSupplyAdjustmentScreen extends StatefulWidget {
  const CreateSupplyAdjustmentScreen({super.key});

  @override
  State<CreateSupplyAdjustmentScreen> createState() =>
      _CreateSupplyAdjustmentScreenState();
}

class _CreateSupplyAdjustmentScreenState
    extends State<CreateSupplyAdjustmentScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey();

  final List<dynamic> _arrItem = [];

  final Map<String, dynamic> _formData = {
    'tanggal': DateFormat('yyyy-MM-dd').format(DateTime.now()),
    'catatan': '',
    'user_id': null,
    'barang': [],
  };

  void onHandleChangeInput(fieldName, value) {
    setState(() {
      _formData[fieldName] = value;
    });
  }

  Future<void> _submit() async {
    try {
      if (_arrItem.isNotEmpty) {
        if (_formKey.currentState!.validate()) {
          _formKey.currentState?.save();
          _formData['barang'] = _arrItem;

          await Provider.of<SupplyAdjustmentProviderService>(context,
                  listen: false)
              .addSupply(_formData);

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
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.chevron_left),
          ),
          title: const Text('Tambah Penyesuaian Persediaan'),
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
                      onHandleChangeInput: onHandleChangeInput,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

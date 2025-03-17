import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/theme.dart';

class FormItemTransfer extends StatefulWidget {
  final String pemidahanId;
  final List<dynamic> arrPemindahan;
  const FormItemTransfer(
      {super.key, required this.arrPemindahan, required this.pemidahanId});

  @override
  State<FormItemTransfer> createState() => _FormItemTransferState();
}

class _FormItemTransferState extends State<FormItemTransfer> {
  final GlobalKey<FormState> _formPemindahanKey = GlobalKey();

  late List<dynamic> listPemindahanPending = [];
  late String nomorPemindahan = '';

  @override
  void initState() {
    super.initState();
  }

  Future<void> _submit() async {
    if (_formPemindahanKey.currentState!.validate()) {
      _formPemindahanKey.currentState?.save();

      List<dynamic> selectedPemindahan = [];
      for (var item in listPemindahanPending) {
        if (item['is_checked'] == true) {
          selectedPemindahan.add(item);
        }
      }

      Navigator.pop(context, selectedPemindahan);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: CustomTheme().containerBottomSheetDecoration(),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomTheme().horizontalLineBottomSheet(),
          Padding(
            padding: const EdgeInsets.only(
              left: 16.0,
              right: 16,
              bottom: 16,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pemindahan',
                        style: TextStyle(
                          fontSize: CustomTheme().fontSize('xl'),
                          fontWeight: CustomTheme().fontWeight('bold'),
                        ),
                      ),
                      Text(
                        'No. Pemindahan: $nomorPemindahan',
                        style:
                            TextStyle(fontSize: CustomTheme().fontSize('sm')),
                      ),
                    ],
                  ),
                ),
                listPemindahanPending.isNotEmpty
                    ? GestureDetector(
                        onTap: _submit,
                        child: Text(
                          'Tambah',
                          style: TextStyle(
                            color: CustomTheme().colors('base'),
                            fontSize: CustomTheme().fontSize('md'),
                            fontWeight: CustomTheme().fontWeight('bold'),
                          ),
                        ),
                      )
                    : Container(),
              ],
            ),
          ),
          Flexible(
            fit: FlexFit.loose,
            child: Scrollbar(
              thickness: 4,
              child: Form(
                key: _formPemindahanKey,
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: listPemindahanPending.length,
                  itemBuilder: (context, index) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                          vertical: 8, horizontal: 16.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    Text(
                                      listPemindahanPending[index]
                                              ['nama_barang']
                                          .toString(),
                                      style: TextStyle(
                                        fontSize: CustomTheme().fontSize('lg'),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      '${listPemindahanPending[index]['qty_kirim'].toString()} ${listPemindahanPending[index]['nama_satuan']}',
                                      style: TextStyle(
                                        fontSize: CustomTheme().fontSize('sm'),
                                      ),
                                    ),
                                    Text(
                                      listPemindahanPending[index]
                                          ['nama_gudang'],
                                      style: TextStyle(
                                        fontSize: CustomTheme().fontSize('sm'),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Checkbox(
                            value: listPemindahanPending[index]['is_checked'] ??
                                false,
                            onChanged: (value) {
                              setState(() {
                                listPemindahanPending[index]['is_checked'] =
                                    value;
                              });
                            },
                          ),
                        ],
                      ),
                    );
                  },
                  separatorBuilder: (BuildContext context, int index) {
                    return const Divider(
                      height: 0,
                      thickness: 0.5,
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/badge.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/helpers/helper.dart';
import 'package:panen_uang_app/models/penjualan/penjualan.dart';
import 'package:panen_uang_app/providers/user_provider.dart';
import 'package:provider/provider.dart';

class FormPenjualan extends StatefulWidget {
  final List<dynamic> arrPenjualan;
  // ignore: prefer_typing_uninitialized_variables
  final onHandleChangeInput;
  // ignore: prefer_typing_uninitialized_variables
  final hitungTotal;

  const FormPenjualan(
      {super.key,
      required this.arrPenjualan,
      this.onHandleChangeInput,
      this.hitungTotal});

  @override
  State<FormPenjualan> createState() => _FormPenjualanState();
}

class _FormPenjualanState extends State<FormPenjualan> {
  final GlobalKey<FormState> _formPenjualanKey = GlobalKey();

  late List<dynamic> barangOption = [];
  late List<dynamic> dataViewPenjualan = [];
  late List<dynamic> satuanPenjualanOption = [];
  late List<dynamic> gudangOption = [];
  late int stokTersedia = 0;
  // late List<dynamic> arrPenjualan = [];
  late List<dynamic> listPenjualanOpen = [];

  Future<void> _getPenjualanOpen() async {
    try {
      final authUser = Provider.of<UserProvider>(context, listen: false).user;
      await Provider.of<PenjualanService>(context, listen: false).getDataOpen({
        'pasgat_id': authUser?.referenceId.toString(),
      });

      final List<dynamic> array =
          // ignore: use_build_context_synchronously
          Provider.of<PenjualanService>(context, listen: false).dataListOpen;

      setState(() {
        for (var item in array) {
          if (widget.arrPenjualan.isNotEmpty) {
            var exist = widget.arrPenjualan.firstWhere(
              (open) => open['penjualan_id'] == item['id'],
            );

            if (exist == null) {
              listPenjualanOpen.add({
                'penjualan_id': item['id'],
                'nomor': item['nomor'],
                'tanggal': item['tanggal'],
                'status': item['status'],
                'total': item['total'],
                'pasgat_id': item['pasgat_id'],
                'is_checked': false
              });
            }
          } else {
            listPenjualanOpen.add({
              'penjualan_id': item['id'],
              'nomor': item['nomor'],
              'tanggal': item['tanggal'],
              'status': item['status'],
              'total': item['total'],
              'pasgat_id': item['pasgat_id'],
              'is_checked': false
            });
          }
        }
      });
    } catch (e) {
      throw Exception("Error fetching barang option: $e");
    }
  }

  @override
  void initState() {
    super.initState();
    _getPenjualanOpen();
  }

  Future<void> _submit() async {
    if (_formPenjualanKey.currentState!.validate()) {
      _formPenjualanKey.currentState?.save();

      var selectedPenjualan = listPenjualanOpen.firstWhere(
        (item) => item['is_checked'] == true,
      );
      Navigator.pop(context, selectedPenjualan);
      widget.onHandleChangeInput('total', selectedPenjualan['total']);
      widget.hitungTotal();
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
              children: [
                Expanded(
                  child: Text(
                    'Penjualan',
                    style: TextStyle(
                      fontSize: CustomTheme().fontSize('xl'),
                      fontWeight: CustomTheme().fontWeight('bold'),
                    ),
                  ),
                ),
                listPenjualanOpen.isNotEmpty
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
                    : Container()
              ],
            ),
          ),
          Flexible(
            fit: FlexFit.loose,
            child: Scrollbar(
              thickness: 4,
              child: Form(
                key: _formPenjualanKey,
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: listPenjualanOpen.length,
                  itemBuilder: (context, index) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                          vertical: 8, horizontal: 16.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      listPenjualanOpen[index]['nomor']
                                          .toString(),
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    CustomBadge(
                                      label: listPenjualanOpen[index]['status']
                                          .toString(),
                                      size: 'xs',
                                      bgColor: CustomTheme().statusColor(
                                        listPenjualanOpen[index]['status']
                                            .toString(),
                                      ),
                                      textColor: CustomTheme().statusTextColor(
                                        listPenjualanOpen[index]['status']
                                            .toString(),
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  Helper().dateConvert(
                                    DateTime.parse(
                                      listPenjualanOpen[index]['tanggal']
                                          .toString(),
                                    ),
                                  ),
                                  style: TextStyle(
                                    fontSize: CustomTheme().fontSize('xs'),
                                  ),
                                ),
                                const SizedBox(
                                  height: 4,
                                ),
                                Container(
                                  alignment: Alignment.centerRight,
                                  child: Text(
                                    Helper().currencyFormat(
                                        listPenjualanOpen[index]['total']),
                                    style: TextStyle(
                                      fontSize: CustomTheme().fontSize('lg'),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Checkbox(
                            value:
                                listPenjualanOpen[index]['is_checked'] ?? false,
                            onChanged: (value) {
                              setState(() {
                                listPenjualanOpen[index]['is_checked'] = value;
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

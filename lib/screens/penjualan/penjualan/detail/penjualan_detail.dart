import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/popup/delete_popup.dart';
import 'package:panen_uang_app/components/popup/error_popup.dart';
import 'package:panen_uang_app/components/popup/process_popup.dart';
import 'package:panen_uang_app/components/popup/success_popup.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/helpers/auth/role_check.dart';
import 'package:panen_uang_app/helpers/helper.dart';
import 'package:panen_uang_app/models/penjualan/penjualan.dart';
import 'package:panen_uang_app/providers/user_provider.dart';
import 'package:panen_uang_app/screens/penjualan/penjualan/detail/tab_barang.dart';
import 'package:panen_uang_app/screens/penjualan/penjualan/detail/tab_detail_penjualan.dart';
import 'package:panen_uang_app/screens/penjualan/penjualan/form/create_penjualan.dart';
import 'package:provider/provider.dart';

class PenjualanDetailScreen extends StatefulWidget {
  final String penjualanId;
  const PenjualanDetailScreen({super.key, required this.penjualanId});

  @override
  State<PenjualanDetailScreen> createState() => _PenjualanDetailScreenState();
}

class _PenjualanDetailScreenState extends State<PenjualanDetailScreen> {
  final RoleService _roleService = RoleService();
  final RoleCheck _roleCheck = RoleCheck();

  final PenjualanService _penjualanService = PenjualanService();
  late List<dynamic> dataPenjualan = [];
  bool _canDelete = false;
  bool _canUpdate = false;

  Future<void> _initializeRoles() async {
    try {
      await _roleService.fetchRole();
      await _roleCheck.loadRoles();

      setState(() {
        _canDelete = _roleCheck.checkRole("Penjualan", "delete");
        _canUpdate = _roleCheck.checkRole("Penjualan", "update");
      });
    } catch (e) {
      throw Exception('Error initializing roles: $e');
    }
  }

  Future<void> _getDataView() async {
    await _penjualanService.getDataView(widget.penjualanId);

    setState(() {
      dataPenjualan = _penjualanService.dataView;
    });
  }

  Future<void> _delete(id) async {
    showDialog(
      context: context,
      builder: (context) {
        return DeletePopup(
          actionNo: () => Navigator.pop(context),
          actionYes: () async {
            try {
              showDialog(
                context: context,
                builder: (context) {
                  return const ProcessPopup();
                },
              );

              await Provider.of<PenjualanService>(context, listen: false)
                  .deletePenjualan(id);

              // ignore: use_build_context_synchronously
              Navigator.pop(context);
              // ignore: use_build_context_synchronously
              Navigator.pop(context);
              // ignore: use_build_context_synchronously
              Navigator.pop(context, true);

              // ignore: use_build_context_synchronously
              showDialog(
                // ignore: use_build_context_synchronously
                context: context,
                builder: (context) {
                  return const SuccessPopup(
                    message: 'Data berhasil dihapus',
                  );
                },
              );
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
          },
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    _initializeRoles();
    _getDataView();
  }

  @override
  Widget build(BuildContext context) {
    final authUser = Provider.of<UserProvider>(context, listen: false).user;
    final List<dynamic> data = dataPenjualan;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
          appBar: AppBar(
            leading: IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.chevron_left),
            ),
            title: const Text('Penjualan'),
            bottom: const TabBar(
              tabs: [
                Tab(text: 'Informasi Umum'),
                Tab(text: 'Data Barang'),
              ],
              labelStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.w400),
            ),
            actions: [
              data.isNotEmpty && authUser?.role == 'Pasgat' ||
                      authUser?.role == 'Pusat'
                  ? PopupMenuButton<String>(
                      color: Colors.white,
                      menuPadding: const EdgeInsets.all(0),
                      onSelected: (String value) async {
                        // final provider = Provider.of<PenjualanService>(context,
                        //     listen: false);
                        // final id = data[0]['id'];
                        // Handle the selected value from the dropdown
                        if (value == "Delete") {
                          _delete(data[0]['id']);
                        }
                        //  else if (value == 'Print') {
                        //   try {
                        //     showDialog(
                        //       context: context,
                        //       barrierDismissible: false,
                        //       builder: (context) => const ProcessPopup(),
                        //     );

                        //     await provider.downloadAndPrintPenjualanPdf(id);

                        //     // ignore: use_build_context_synchronously
                        //     Navigator.pop(context); // close ProcessPopup
                        //   } catch (e) {
                        //     // ignore: use_build_context_synchronously
                        //     Navigator.pop(context); // close ProcessPopup
                        //     // ignore: use_build_context_synchronously
                        //     showDialog(
                        //       // ignore: use_build_context_synchronously
                        //       context: context,
                        //       builder: (context) =>
                        //           ErrorPopup(message: e.toString()),
                        //     );
                        //   }
                        // }
                        else {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => CreatePenjualanScreen(
                                existingData: data[0], // pass the entire item
                              ),
                            ),
                          ).then((updated) {
                            if (updated == true) {
                              _getDataView(); // refresh the detail view after update
                            }
                          });
                        }
                      },
                      itemBuilder: (BuildContext context) {
                        return [
                          if (_canUpdate &&
                              data[0]['status'] == 'Belum Dibayar')
                            const PopupMenuItem<String>(
                              value: 'Edit',
                              child: Text('Edit'),
                            ),
                          if (_canDelete &&
                              data[0]['status'] == 'Belum Dibayar' &&
                              data[0]['pasgat_id'].toString() ==
                                  authUser?.referenceId &&
                              authUser?.role == 'Pasgat')
                            const PopupMenuItem<String>(
                              value: 'Delete',
                              child: Text('Delete'),
                            ),
                          const PopupMenuItem<String>(
                            value: 'Print',
                            child: Text('Print'),
                          ),
                        ];
                      },
                      icon: const Icon(
                          Icons.more_vert), // Icon for the dropdown menu
                    )
                  : Container(),
            ],
          ),
          body: Column(
            children: [
              Expanded(
                child: TabBarView(
                  children: [
                    TabDetailPenjualan(data: data),
                    TabBarang(data: data),
                  ],
                ),
              ),
              data.isNotEmpty
                  ? Container(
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
                                  fontWeight:
                                      CustomTheme().fontWeight('semibold'),
                                ),
                              ),
                              Text(
                                Helper().currencyFormat(data[0]['subtotal']),
                                style: TextStyle(
                                  fontSize: CustomTheme().fontSize('lg'),
                                  fontWeight:
                                      CustomTheme().fontWeight('semibold'),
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
                                  fontWeight:
                                      CustomTheme().fontWeight('semibold'),
                                ),
                              ),
                              Text(
                                Helper().currencyFormat(data[0]['diskon']),
                                style: TextStyle(
                                  fontSize: CustomTheme().fontSize('lg'),
                                  fontWeight:
                                      CustomTheme().fontWeight('semibold'),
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
                                  fontWeight:
                                      CustomTheme().fontWeight('semibold'),
                                ),
                              ),
                              Text(
                                Helper().currencyFormat(data[0]['total']),
                                style: TextStyle(
                                  fontSize: CustomTheme().fontSize('lg'),
                                  fontWeight:
                                      CustomTheme().fontWeight('semibold'),
                                ),
                              ),
                            ],
                          )
                        ],
                      ),
                    )
                  : Container(),
            ],
          )),
    );
  }
}

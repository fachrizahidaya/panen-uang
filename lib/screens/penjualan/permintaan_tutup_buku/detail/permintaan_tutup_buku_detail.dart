import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/popup/delete_popup.dart';
import 'package:panen_uang_app/components/popup/error_popup.dart';
import 'package:panen_uang_app/components/popup/process_popup.dart';
import 'package:panen_uang_app/components/popup/success_popup.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/helpers/auth/role_check.dart';
import 'package:panen_uang_app/helpers/helper.dart';
import 'package:panen_uang_app/models/penjualan/permintaan_tutup_buku.dart';
import 'package:panen_uang_app/providers/user_provider.dart';
import 'package:panen_uang_app/screens/penjualan/permintaan_tutup_buku/detail/tab_detail.dart';
import 'package:panen_uang_app/screens/penjualan/permintaan_tutup_buku/detail/tab_penjualan.dart';
import 'package:provider/provider.dart';

class PermintaanTutupBukuDetailScreen extends StatefulWidget {
  final String permintaanTutupBukuId;
  const PermintaanTutupBukuDetailScreen(
      {super.key, required this.permintaanTutupBukuId});

  @override
  State<PermintaanTutupBukuDetailScreen> createState() =>
      _PermintaanTutupBukuDetailScreenState();
}

class _PermintaanTutupBukuDetailScreenState
    extends State<PermintaanTutupBukuDetailScreen> {
  final RoleService _roleService = RoleService();
  final RoleCheck _roleCheck = RoleCheck();

  late List<dynamic> dataPenjualan = [];
  bool _canDelete = false;

  Future<void> _initializeRoles() async {
    try {
      await _roleService.fetchRole();
      await _roleCheck.loadRoles();

      setState(() {
        _canDelete = _roleCheck.checkRole("Permintaan Tutup Buku", "delete");
      });
    } catch (e) {
      throw Exception('Error initializing roles: $e');
    }
  }

  Future<void> _getDataView() async {
    await Provider.of<PermintaanTutupBukuService>(context, listen: false)
        .getDataView(widget.permintaanTutupBukuId);

    setState(() {
      dataPenjualan =
          Provider.of<PermintaanTutupBukuService>(context, listen: false)
              .dataView;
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

              await Provider.of<PermintaanTutupBukuService>(context,
                      listen: false)
                  .delete(id);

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
          title: const Text('Permintaan Tutup Buku'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Informasi Umum'),
              Tab(text: 'Data Penjualan'),
            ],
            labelStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.w400),
          ),
          actions: [
            data.isNotEmpty &&
                    data[0]['pasgat_id'].toString() == authUser?.referenceId &&
                    authUser?.role == 'Pasgat' &&
                    data[0]['status'] == 'Diproses'
                ? PopupMenuButton<String>(
                    color: Colors.white,
                    menuPadding: const EdgeInsets.all(0),
                    onSelected: (String value) async {
                      // final provider = Provider.of<PermintaanTutupBukuService>(
                      //     context,
                      //     listen: false);
                      // final id = data[0]['id'];
                      // Handle the selected value from the dropdown
                      if (value == "Delete") {
                        _delete(data[0]['id']);
                      }
                      //  else {
                      //   try {
                      //     showDialog(
                      //       context: context,
                      //       barrierDismissible: false,
                      //       builder: (context) => const ProcessPopup(),
                      //     );

                      //     await provider
                      //         .downloadAndPrintPermintaanTutupBukuPdf(id);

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
                    },
                    itemBuilder: (BuildContext context) {
                      return [
                        if (_canDelete)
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
            // Adding a dropdown menu to the AppBar actions
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: TabBarView(
                children: [
                  TabDetail(data: data),
                  TabPenjualan(data: data),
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
                              'Total Penjualan',
                              style: TextStyle(
                                fontSize: CustomTheme().fontSize('lg'),
                                fontWeight:
                                    CustomTheme().fontWeight('semibold'),
                              ),
                            ),
                            Text(
                              Helper()
                                  .currencyFormat(data[0]['total_penjualan']),
                              style: TextStyle(
                                fontSize: CustomTheme().fontSize('lg'),
                                fontWeight:
                                    CustomTheme().fontWeight('semibold'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  )
                : Container(),
          ],
        ),
      ),
    );
  }
}

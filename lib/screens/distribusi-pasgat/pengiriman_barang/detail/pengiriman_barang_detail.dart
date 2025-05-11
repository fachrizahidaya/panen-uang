import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/popup/delete_popup.dart';
import 'package:panen_uang_app/components/popup/error_popup.dart';
import 'package:panen_uang_app/components/popup/process_popup.dart';
import 'package:panen_uang_app/components/popup/success_popup.dart';
import 'package:panen_uang_app/helpers/auth/role_check.dart';
import 'package:panen_uang_app/models/distribusi-pasgat/distribusi_pasgat_provider.dart';
import 'package:panen_uang_app/providers/user_provider.dart';
import 'package:panen_uang_app/screens/distribusi-pasgat/pengiriman_barang/detail/tab_detail.dart';
import 'package:panen_uang_app/screens/distribusi-pasgat/pengiriman_barang/detail/tab_barang.dart';
import 'package:provider/provider.dart';

class PengirimanBarangPasgatDetailScreen extends StatefulWidget {
  final String pengirimanBarangPasgatId;
  const PengirimanBarangPasgatDetailScreen(
      {super.key, required this.pengirimanBarangPasgatId});

  @override
  State<PengirimanBarangPasgatDetailScreen> createState() =>
      _PengirimanBarangPasgatDetailScreenState();
}

class _PengirimanBarangPasgatDetailScreenState
    extends State<PengirimanBarangPasgatDetailScreen> {
  final RoleService _roleService = RoleService();
  final RoleCheck _roleCheck = RoleCheck();

  late List<dynamic> dataPenjualan = [];
  bool _canDelete = false;

  Future<void> _initializeRoles() async {
    try {
      await _roleService.fetchRole();
      await _roleCheck.loadRoles();

      setState(() {
        _canDelete =
            _roleCheck.checkRole("/pengiriman-barang-pasgat", "delete");
      });
    } catch (e) {
      throw Exception('Error initializing roles: $e');
    }
  }

  Future<void> _getDataView() async {
    await Provider.of<DistribusiPasgatProvider>(context, listen: false)
        .getDataView(
            '/pengiriman-barang-pasgat', widget.pengirimanBarangPasgatId);

    setState(() {
      dataPenjualan =
          Provider.of<DistribusiPasgatProvider>(context, listen: false)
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

              await Provider.of<DistribusiPasgatProvider>(context,
                      listen: false)
                  .delete('/pengiriman-barang-pasgat', id);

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
          title: const Text('Pengiriman Barang'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Informasi Umum'),
              Tab(text: 'Data Barang'),
            ],
            labelStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.w400),
          ),
          actions: [
            data.isNotEmpty &&
                    data[0]['kopasgat_id'].toString() ==
                        authUser?.referenceId &&
                    authUser?.role == 'Kopasgat'
                ? PopupMenuButton<String>(
                    color: Colors.white,
                    menuPadding: const EdgeInsets.all(0),
                    onSelected: (String value) async {
                      // final provider = Provider.of<DistribusiPasgatProvider>(
                      //     context,
                      //     listen: false);
                      // final id = data[0]['id'];
                      // Handle the selected value from the dropdown
                      if (value == "Delete") {
                        _delete(data[0]['id']);
                      }
                      // else {
                      //   try {
                      //     showDialog(
                      //       context: context,
                      //       barrierDismissible: false,
                      //       builder: (context) => const ProcessPopup(),
                      //     );

                      //     await provider.downloadAndPrintPdf(
                      //         '/pengiriman-barang-pasgat', id);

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
                        if (_canDelete &&
                            data[0]['status'] == 'Dikirim' &&
                            authUser?.role == 'Kopasgat')
                          const PopupMenuItem<String>(
                            value: 'Delete',
                            child: Text('Delete'),
                          ),
                        // const PopupMenuItem<String>(
                        //   value: 'Print',
                        //   child: Text('Print'),
                        // )
                      ];
                    },
                    icon: const Icon(
                        Icons.more_vert), // Icon for the dropdown menu
                  )
                : Container(),
          ],
        ),
        body: TabBarView(
          children: [
            TabDetail(data: data),
            TabBarang(data: data),
          ],
        ),
      ),
    );
  }
}

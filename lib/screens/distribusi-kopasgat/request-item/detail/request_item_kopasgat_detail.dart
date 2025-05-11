import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/popup/delete_popup.dart';
import 'package:panen_uang_app/components/popup/error_popup.dart';
import 'package:panen_uang_app/components/popup/process_popup.dart';
import 'package:panen_uang_app/components/popup/success_popup.dart';
import 'package:panen_uang_app/helpers/auth/role_check.dart';
import 'package:panen_uang_app/models/distribusi-kopasgat/kopasgat_distribution_provider.dart';
import 'package:panen_uang_app/models/distribusi-kopasgat/request_item_kopasgat.dart';
import 'package:panen_uang_app/providers/user_provider.dart';
import 'package:panen_uang_app/screens/distribusi-kopasgat/request-item/detail/tab_history.dart';
import 'package:panen_uang_app/screens/distribusi-kopasgat/request-item/detail/tab_information.dart';
import 'package:panen_uang_app/screens/distribusi-kopasgat/request-item/detail/tab_item_list.dart';
import 'package:panen_uang_app/screens/distribusi-kopasgat/request-item/form/create_request_item.dart';
import 'package:provider/provider.dart';

class RequestItemKopasgatDetailScreen extends StatefulWidget {
  final String requestItemId;

  const RequestItemKopasgatDetailScreen(
      {super.key, required this.requestItemId});

  @override
  State<RequestItemKopasgatDetailScreen> createState() =>
      _RequestItemKopasgatDetailScreenState();
}

class _RequestItemKopasgatDetailScreenState
    extends State<RequestItemKopasgatDetailScreen> {
  final RequestItemKopasgatService _requestItemService =
      RequestItemKopasgatService();

  late List<dynamic> requestItemData = [];
  final RoleService _roleService = RoleService();
  final RoleCheck _roleCheck = RoleCheck();
  bool _canDelete = false;
  bool _canUpdate = false;

  Future<void> _initializeRoles() async {
    try {
      await _roleService.fetchRole();
      await _roleCheck.loadRoles();

      setState(() {
        _canDelete = _roleCheck.checkRole("Permintaan Barang", "delete");
        _canUpdate = _roleCheck.checkRole("Permintaan Barang", "update");
      });
    } catch (e) {
      throw Exception('Error initializing roles: $e');
    }
  }

  Future<void> _getDataView() async {
    await _requestItemService.getDataView(widget.requestItemId);

    setState(() {
      requestItemData = _requestItemService.dataView;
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

              await Provider.of<KopasgatDistributionProvider>(context,
                      listen: false)
                  .delete('/permintaan-barang-kopasgat', id);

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
    _getDataView();
    _initializeRoles();
  }

  @override
  Widget build(BuildContext context) {
    final authUser = Provider.of<UserProvider>(context, listen: false).user;

    final List<dynamic> data = requestItemData;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Permintaan Barang'),
          bottom: const TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(text: 'Informasi'),
              Tab(text: 'Daftar Barang'),
              Tab(text: 'Histori Pengiriman'),
            ],
            labelStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.w400),
          ),
          actions: [
            data.isNotEmpty && authUser?.role == 'Kopasgat'
                ? PopupMenuButton<String>(
                    color: Colors.white,
                    menuPadding: const EdgeInsets.all(0),
                    onSelected: (String value) async {
                      // final provider =
                      //     Provider.of<KopasgatDistributionProvider>(context,
                      //         listen: false);
                      // final id = data[0]['id'];
                      // Handle the selected value from the dropdown
                      if (value == "Delete") {
                        _delete(data[0]['id']);
                      }
                      // else if (value == 'Print') {
                      //   try {
                      //     showDialog(
                      //       context: context,
                      //       barrierDismissible: false,
                      //       builder: (context) => const ProcessPopup(),
                      //     );

                      //     await provider.downloadAndPrintPdf(
                      //         '/permintaan-barang-kopasgat', id);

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
                            builder: (_) => CreateRequestItemScreen(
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
                        if (_canUpdate && data[0]['status'] == 'Diproses')
                          const PopupMenuItem<String>(
                            value: 'Edit',
                            child: Text('Edit'),
                          ),
                        if (_canDelete &&
                            data[0]['status'] == 'Diproses' &&
                            authUser?.role == 'Kopasgat')
                          const PopupMenuItem<String>(
                            value: 'Delete',
                            child: Text('Delete'),
                          ),
                        // const PopupMenuItem<String>(
                        //   value: 'Print',
                        //   child: Text('Print'),
                        // ),
                      ];
                    },
                    icon: const Icon(
                        Icons.more_vert), // Icon for the dropdown menu
                  )
                : Container()
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: TabBarView(
                children: [
                  TabInformation(data: data),
                  TabItemList(data: data),
                  TabHistory(data: data)
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

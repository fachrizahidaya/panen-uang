import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/popup/delete_popup.dart';
import 'package:panen_uang_app/components/popup/error_popup.dart';
import 'package:panen_uang_app/components/popup/process_popup.dart';
import 'package:panen_uang_app/components/popup/success_popup.dart';
import 'package:panen_uang_app/helpers/auth/role_check.dart';
import 'package:panen_uang_app/models/distribusi-kopasgat/delivery_item_kopasgat.dart';
import 'package:panen_uang_app/models/distribusi-kopasgat/kopasgat_distribution_provider.dart';
import 'package:panen_uang_app/providers/user_provider.dart';
import 'package:panen_uang_app/screens/distribusi-kopasgat/delivery-item/detail/tab_history.dart';
import 'package:panen_uang_app/screens/distribusi-kopasgat/delivery-item/detail/tab_information.dart';
import 'package:panen_uang_app/screens/distribusi-kopasgat/delivery-item/detail/tab_item_list.dart';
import 'package:provider/provider.dart';

class DeliveryItemKopasgatDetailScreen extends StatefulWidget {
  final String deliveryItemId;

  const DeliveryItemKopasgatDetailScreen(
      {super.key, required this.deliveryItemId});

  @override
  State<DeliveryItemKopasgatDetailScreen> createState() =>
      _DeliveryItemKopasgatDetailScreenState();
}

class _DeliveryItemKopasgatDetailScreenState
    extends State<DeliveryItemKopasgatDetailScreen> {
  final DeliveryItemKopasgatService _deliveryItemService =
      DeliveryItemKopasgatService();
  late List<dynamic> deliveryItemData = [];
  final RoleService _roleService = RoleService();
  final RoleCheck _roleCheck = RoleCheck();
  bool _canDelete = false;

  Future<void> _initializeRoles() async {
    try {
      await _roleService.fetchRole();
      await _roleCheck.loadRoles();

      setState(() {
        _canDelete = _roleCheck.checkRole("Pengiriman Barang", "delete");
      });
    } catch (e) {
      throw Exception('Error initializing roles: $e');
    }
  }

  Future<void> _getDataView() async {
    await _deliveryItemService.getDataView(widget.deliveryItemId);

    setState(() {
      deliveryItemData = _deliveryItemService.dataView;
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
                  .delete('/pengiriman-barang-kopasgat', id);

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

    final List<dynamic> data = deliveryItemData;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Pengiriman Barang'),
          bottom: const TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(text: 'Informasi'),
              Tab(text: 'Daftar Barang'),
              Tab(text: 'Histori Terima Barang'),
            ],
            labelStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.w400),
          ),
          actions: [
            data.isNotEmpty && authUser?.role == 'Pusat'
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
                      // else {
                      //   try {
                      //     showDialog(
                      //       context: context,
                      //       barrierDismissible: false,
                      //       builder: (context) => const ProcessPopup(),
                      //     );

                      //     await provider.downloadAndPrintPdf(
                      //         '/pengiriman-barang-kopasgat', id);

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
                            authUser?.role == 'Pusat')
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

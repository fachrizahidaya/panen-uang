import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/popup/delete_popup.dart';
import 'package:panen_uang_app/components/popup/error_popup.dart';
import 'package:panen_uang_app/components/popup/process_popup.dart';
import 'package:panen_uang_app/components/popup/success_popup.dart';
import 'package:panen_uang_app/helpers/auth/role_check.dart';
import 'package:panen_uang_app/models/pembelian/receive_item.dart';
import 'package:panen_uang_app/models/pembelian/receive_item_provider.dart';
import 'package:panen_uang_app/screens/pembelian/receive-item/detail/tab_information.dart';
import 'package:panen_uang_app/screens/pembelian/receive-item/detail/tab_invoice.dart';
import 'package:panen_uang_app/screens/pembelian/receive-item/detail/tab_item_list.dart';
import 'package:provider/provider.dart';

class ReceiveItemDetailScreen extends StatefulWidget {
  final String receiveItemId;

  const ReceiveItemDetailScreen({super.key, required this.receiveItemId});

  @override
  State<ReceiveItemDetailScreen> createState() =>
      _ReceiveItemDetailScreenState();
}

class _ReceiveItemDetailScreenState extends State<ReceiveItemDetailScreen> {
  final ReceiveItemService _receiveItemService = ReceiveItemService();
  final RoleService _roleService = RoleService();
  final RoleCheck _roleCheck = RoleCheck();
  late List<dynamic> receiveItemData = [];
  bool _canDelete = false;

  Future<void> _initializeRoles() async {
    try {
      await _roleService.fetchRole();
      await _roleCheck.loadRoles();

      setState(() {
        _canDelete = _roleCheck.checkRole("Penerimaan Barang", "delete");
      });
    } catch (e) {
      throw Exception('Error initializing roles: $e');
    }
  }

  Future<void> _getDataView() async {
    await _receiveItemService.getDataView(widget.receiveItemId);

    setState(() {
      receiveItemData = _receiveItemService.dataView;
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

              await Provider.of<ReceiveItemProviderService>(context,
                      listen: false)
                  .deleteReceiveItem(id);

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
    final List<dynamic> data = receiveItemData;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Penerimaan Barang'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Informasi'),
              Tab(text: 'Daftar Barang'),
              Tab(text: 'Faktur'),
            ],
            labelStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.w400),
          ),
          actions: [
            data.isNotEmpty && _canDelete
                ? PopupMenuButton<String>(
                    color: Colors.white,
                    menuPadding: const EdgeInsets.all(0),
                    onSelected: (String value) async {
                      // final provider = Provider.of<ReceiveItemProviderService>(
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

                      //     await provider.downloadAndPrintReceiveItemPdf(id);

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
                        if (data[0]['status'] == 'Diterima')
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
                  TabInvoice(data: data),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

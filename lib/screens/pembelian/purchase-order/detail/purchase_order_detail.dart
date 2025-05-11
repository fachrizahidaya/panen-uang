import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/popup/delete_popup.dart';
import 'package:panen_uang_app/components/popup/error_popup.dart';
import 'package:panen_uang_app/components/popup/process_popup.dart';
import 'package:panen_uang_app/components/popup/success_popup.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/helpers/auth/role_check.dart';
import 'package:panen_uang_app/helpers/helper.dart';
import 'package:panen_uang_app/models/pembelian/purchase_order.dart';
import 'package:panen_uang_app/models/pembelian/purchase_order_provider.dart';
import 'package:panen_uang_app/screens/pembelian/purchase-order/detail/tab_information.dart';
import 'package:panen_uang_app/screens/pembelian/purchase-order/detail/tab_item_list.dart';
import 'package:panen_uang_app/screens/pembelian/purchase-order/form/create_purchase_order.dart';
import 'package:provider/provider.dart';

class PurchaseOrderDetailScreen extends StatefulWidget {
  final String purchaseOrderId;

  const PurchaseOrderDetailScreen({super.key, required this.purchaseOrderId});

  @override
  State<PurchaseOrderDetailScreen> createState() =>
      _PurchaseOrderDetailScreenState();
}

class _PurchaseOrderDetailScreenState extends State<PurchaseOrderDetailScreen> {
  final PurchaseOrderService _purchaseOrderService = PurchaseOrderService();
  final RoleService _roleService = RoleService();
  final RoleCheck _roleCheck = RoleCheck();

  late List<dynamic> purchaseOrderData = [];
  bool _canDelete = false;
  bool _canUpdate = false;

  Future<void> _initializeRoles() async {
    try {
      await _roleService.fetchRole();
      await _roleCheck.loadRoles();

      setState(() {
        _canDelete = _roleCheck.checkRole("Pesanan Pembelian", "delete");
        _canUpdate = _roleCheck.checkRole("Pesanan Pembelian", "update");
      });
    } catch (e) {
      throw Exception('Error initializing roles: $e');
    }
  }

  Future<void> _getDataView() async {
    await _purchaseOrderService.getDataView(widget.purchaseOrderId);

    setState(() {
      purchaseOrderData = _purchaseOrderService.dataView;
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

              await Provider.of<PurchaseOrderProviderService>(context,
                      listen: false)
                  .deletePurchaseOrder(id);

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
    final List<dynamic> data = purchaseOrderData;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Pesanan Pembelian'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Informasi'),
              Tab(text: 'Daftar Barang'),
            ],
            labelStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.w400),
          ),
          actions: [
            data.isNotEmpty && _canDelete
                ? PopupMenuButton<String>(
                    color: Colors.white,
                    menuPadding: const EdgeInsets.all(0),
                    onSelected: (String value) async {
                      // final provider =
                      //     Provider.of<PurchaseOrderProviderService>(context,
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

                      //     await provider.downloadAndPrintPurchaseOrderPdf(id);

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
                            builder: (_) => CreatePurchaseOrderScreen(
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
                        if (data[0]['status'] == 'Diproses')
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
                : Container()
          ],
        ),
      ),
    );
  }
}

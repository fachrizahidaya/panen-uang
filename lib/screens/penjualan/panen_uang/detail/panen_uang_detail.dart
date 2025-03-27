import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/button/custom_floating_action_button.dart';
import 'package:panen_uang_app/components/popup/confirm_popup.dart';
import 'package:panen_uang_app/components/popup/delete_popup.dart';
import 'package:panen_uang_app/components/popup/error_popup.dart';
import 'package:panen_uang_app/components/popup/process_popup.dart';
import 'package:panen_uang_app/components/popup/success_popup.dart';
import 'package:panen_uang_app/helpers/auth/role_check.dart';
import 'package:panen_uang_app/models/penjualan/panen_uang.dart';
import 'package:panen_uang_app/providers/user_provider.dart';
import 'package:panen_uang_app/screens/penjualan/panen_uang/detail/tab_danjen.dart';
import 'package:panen_uang_app/screens/penjualan/panen_uang/detail/tab_dankopasgat.dart';
import 'package:panen_uang_app/screens/penjualan/panen_uang/detail/tab_detail.dart';
import 'package:panen_uang_app/screens/penjualan/panen_uang/detail/tab_kopasgat.dart';
import 'package:panen_uang_app/screens/penjualan/panen_uang/detail/tab_panglima.dart';
import 'package:panen_uang_app/screens/penjualan/panen_uang/detail/tab_pasgat.dart';
import 'package:panen_uang_app/screens/penjualan/panen_uang/detail/tab_wadanjen.dart';
import 'package:provider/provider.dart';

class PanenUangDetailScreen extends StatefulWidget {
  final String panenUangId;
  const PanenUangDetailScreen({super.key, required this.panenUangId});

  @override
  State<PanenUangDetailScreen> createState() => _PanenUangDetailScreenState();
}

class _PanenUangDetailScreenState extends State<PanenUangDetailScreen> {
  final RoleService _roleService = RoleService();
  final RoleCheck _roleCheck = RoleCheck();

  final UserProvider _userProvider = UserProvider();
  final PanenUangService _panenUangService = PanenUangService();
  late List<dynamic> dataView = [];
  bool _canDelete = false;

  Future<void> _initializeRoles() async {
    try {
      await _roleService.fetchRole();
      await _roleCheck.loadRoles();

      setState(() {
        _canDelete = _roleCheck.checkRole("Panen Uang", "delete");
      });
    } catch (e) {
      throw Exception('Error initializing roles: $e');
    }
  }

  Future<void> _getDataView() async {
    await _panenUangService.getDataView(widget.panenUangId);

    setState(() {
      dataView = _panenUangService.dataView;
    });
  }

  Future<void> _hitungPanenUang() async {
    showDialog(
        context: context,
        builder: (context) {
          return ConfirmPopup(
            title: 'Hitung Panen Uang',
            message: 'Anda yakin ingin menghitung panen uang?',
            actionNo: () => Navigator.pop(context),
            actionYes: () async {
              await Provider.of<PanenUangService>(context, listen: false)
                  .hitungPanenUang(widget.panenUangId);

              // ignore: use_build_context_synchronously
              Navigator.pop(context, true);

              _getDataView();
            },
          );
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

              await Provider.of<PanenUangService>(context, listen: false)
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
    _getDataView();
    _initializeRoles();
  }

  @override
  Widget build(BuildContext context) {
    final authUser = Provider.of<UserProvider>(context, listen: false).user;
    final List<dynamic> data = dataView;

    return DefaultTabController(
      length: 7,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.chevron_left),
          ),
          title: const Text('Panen Uang'),
          bottom: const TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(text: 'Informasi Umum'),
              Tab(text: 'Pasgat'),
              Tab(text: 'Kopasgat'),
              Tab(text: 'Dankopasgat'),
              Tab(text: 'Wadanjen'),
              Tab(text: 'Danjen'),
              Tab(text: 'Panglima'),
            ],
            labelStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.w400),
          ),
          actions: [
            data.isNotEmpty && _canDelete && data[0]['closed'] == 0
                ? PopupMenuButton<String>(
                    color: Colors.white,
                    menuPadding: const EdgeInsets.all(0),
                    onSelected: (String value) {
                      // Handle the selected value from the dropdown
                      if (value == "Delete") {
                        _delete(data[0]['id']);
                      }
                    },
                    itemBuilder: (BuildContext context) {
                      return [
                        const PopupMenuItem<String>(
                          value: 'Delete',
                          child: Text('Delete'),
                        ),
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
            TabPasgat(data: data),
            TabKopasgat(data: data),
            TabDankopasgat(data: data),
            TabWadanjen(data: data),
            TabDanjen(data: data),
            TabPanglima(data: data),
          ],
        ),
        floatingActionButton: Visibility(
          visible: data.isNotEmpty && data[0]['status'] == 'Belum Diproses',
          child: CustomFloatingActionButton(
            onPressed: () => _hitungPanenUang(),
            icon: const Icon(
              Icons.calculate,
              color: Colors.white,
            ),
          ),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      ),
    );
  }
}

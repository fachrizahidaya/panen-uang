import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/badge.dart';
import 'package:panen_uang_app/components/button/custom_floating_action_button.dart';
import 'package:panen_uang_app/components/dataview/view_text.dart';
import 'package:panen_uang_app/components/popup/confirm_popup.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/helpers/helper.dart';
import 'package:panen_uang_app/models/penjualan/panen_uang.dart';
import 'package:provider/provider.dart';

class TabDetail extends StatefulWidget {
  // ignore: prefer_typing_uninitialized_variables
  final data;
  // ignore: prefer_typing_uninitialized_variables
  final getDataView;
  const TabDetail({
    super.key,
    this.data,
    this.getDataView,
  });

  @override
  State<TabDetail> createState() => _TabDetailState();
}

class _TabDetailState extends State<TabDetail> {
  Future<void> _buatPanenUang() async {
    showDialog(
        context: context,
        builder: (context) {
          return ConfirmPopup(
            title: 'Buat Panen Uang',
            message: 'Anda yakin ingin membuat panen uang?',
            actionNo: () => Navigator.pop(context),
            actionYes: () async {
              await Provider.of<PanenUangService>(context, listen: false)
                  .buatPanenUang(widget.data[0]['id'].toString());

              // ignore: use_build_context_synchronously
              Navigator.pop(context, true);

              widget.getDataView();
            },
          );
        });
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final List<dynamic> data = widget.data;

    return Scaffold(
      backgroundColor: const Color(0xFFEBEBEB),
      body: SizedBox(
        width: MediaQuery.of(context).size.width,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Card(
            child: Container(
              padding: const EdgeInsets.all(12),
              child: data.isNotEmpty
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                          CustomBadge(
                            label: data[0]['status'].toString(),
                            size: 'md',
                            bgColor: CustomTheme().statusColor(
                              data[0]['status'].toString(),
                            ),
                            textColor: CustomTheme().statusTextColor(
                              data[0]['status'].toString(),
                            ),
                          ),
                          CustomTheme().vGap('xl'),
                          ViewText(
                            viewLabel: 'Nomor',
                            viewValue: data[0]['nomor'].toString(),
                          ),
                          CustomTheme().vGap('xl'),
                          ViewText(
                            viewLabel: 'Tgl. Tutup Buku',
                            viewValue: Helper().dateConvert(
                              DateTime.parse(data[0]['tanggal']),
                            ),
                          ),
                          CustomTheme().vGap('xl'),
                          ViewText(
                            viewLabel: 'Tipe Tutup Buku',
                            viewValue: data[0]['tipe_tutup_buku'],
                          ),
                          CustomTheme().vGap('xl'),
                          ViewText(
                            viewLabel: 'Periode Penjualan',
                            viewValue: "${Helper().dateConvert(
                              DateTime.parse(data[0]['mulai_tanggal']),
                            )} - ${Helper().dateConvert(
                              DateTime.parse(data[0]['sampai_tanggal']),
                            )}",
                          ),
                          CustomTheme().vGap('xl'),
                          ViewText(
                            viewLabel: 'Catatan',
                            viewValue: data[0]['notes'] ?? "-",
                          ),
                        ])
                  : Container(),
            ),
          ),
        ),
      ),
      floatingActionButton: Visibility(
        visible: data.isNotEmpty && data[0]['status'] == 'Diproses',
        child: CustomFloatingActionButton(
          onPressed: () => _buatPanenUang(),
          icon: const Icon(
            Icons.calculate,
            color: Colors.white,
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}

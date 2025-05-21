import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:panen_uang_app/components/form/form_dropdown.dart';
import 'package:panen_uang_app/components/form/form_group.dart';
import 'package:panen_uang_app/components/form/form_group_text_multiline.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/models/penjualan/penjualan.dart';
import 'package:panen_uang_app/models/penjualan/permintaan_tutup_buku.dart';
import 'package:panen_uang_app/models/penjualan/tutup_buku.dart';
import 'package:provider/provider.dart';

class TabFormInfo extends StatefulWidget {
  // ignore: prefer_typing_uninitialized_variables
  final formData;
  final List<dynamic> arrPenjualan;
  // ignore: prefer_typing_uninitialized_variables
  final onHandleChangeInput;
  const TabFormInfo(
      {super.key,
      this.formData,
      required this.arrPenjualan,
      this.onHandleChangeInput});

  @override
  State<TabFormInfo> createState() => _TabFormInfoState();
}

class _TabFormInfoState extends State<TabFormInfo> {
  final TextEditingController _tanggalController = TextEditingController();
  final TextEditingController _mulaiTanggalController = TextEditingController();
  final TextEditingController _sampaiTanggalController =
      TextEditingController();
  final TextEditingController _catatanController = TextEditingController();
  late List<dynamic> tipeTutupBukuOption = [
    {'label': 'Periode', 'value': 'Periode'},
    {'label': 'Permintaan', 'value': 'Permintaan'},
  ];
  late List<dynamic> dataPeriodeTerakhir = [];
  late List<dynamic> dataListOpen = [];

  Future<void> _getPenjualanOpen() async {
    await Provider.of<PenjualanService>(context, listen: false).getDataOpen({
      'mulai_tanggal': _mulaiTanggalController.text,
      'sampai_tanggal': _sampaiTanggalController.text,
    });

    final List<dynamic> array =
        // ignore: use_build_context_synchronously
        Provider.of<PenjualanService>(context, listen: false).dataListOpen;

    setState(() {
      widget.arrPenjualan.clear();
      dataListOpen.clear();
      widget.onHandleChangeInput('mulai_tanggal', _mulaiTanggalController.text);
      widget.onHandleChangeInput(
          'sampai_tanggal', _sampaiTanggalController.text);

      num totalPenjualan = 0;
      for (var item in array) {
        dataListOpen.add({
          'penjualan_id': item['id'],
          'nomor': item['nomor'],
          'tanggal': item['tanggal'],
          'pasgat': item['pasgat'],
          'pasgat_id': item['pasgat_id'],
          'total_penjualan': item['total'],
        });

        totalPenjualan = totalPenjualan + item['total'];
      }

      widget.arrPenjualan.addAll(dataListOpen);
      widget.onHandleChangeInput('total_penjualan', totalPenjualan);
    });

    // Navigator.pop(context);
  }

  Future<void> _getPermintaanTutupBukuOpen() async {
    await Provider.of<PermintaanTutupBukuService>(context, listen: false)
        .getDataOpen({
      'mulai_tanggal': _mulaiTanggalController.text,
      'sampai_tanggal': _sampaiTanggalController.text,
    });

    final List<dynamic> array =
        // ignore: use_build_context_synchronously
        Provider.of<PermintaanTutupBukuService>(context, listen: false)
            .dataListOpen;

    setState(() {
      widget.arrPenjualan.clear();
      dataListOpen.clear();
      widget.onHandleChangeInput('mulai_tanggal', _mulaiTanggalController.text);
      widget.onHandleChangeInput(
          'sampai_tanggal', _sampaiTanggalController.text);

      num totalPenjualan = 0;
      for (var item in array) {
        dataListOpen.add({
          'permintaan_tutup_buku_id': item['id'],
          'penjualan_id': item['penjualan']['id'],
          'nomor': item['penjualan']['nomor'],
          'tanggal': item['penjualan']['tanggal'],
          'pasgat': item['penjualan']['pasgat'],
          'pasgat_id': item['penjualan']['pasgat_id'],
          'total_penjualan': item['penjualan']['total'],
        });

        totalPenjualan = totalPenjualan + item['total'];
      }

      widget.arrPenjualan.addAll(dataListOpen);
      widget.onHandleChangeInput('total_penjualan', totalPenjualan);
    });

    // Navigator.pop(context);
  }

  Future<void> _getPeriodeTerakhir() async {
    await Provider.of<TutupBukuService>(context, listen: false)
        .getPeriodeTerakhir(widget.formData['tipe_tutup_buku']);

    setState(() {
      dataPeriodeTerakhir =
          Provider.of<TutupBukuService>(context, listen: false)
              .dataPeriodeTerakhir;

      if (dataPeriodeTerakhir.isNotEmpty &&
          dataPeriodeTerakhir[0]['periode'] != '') {
        _mulaiTanggalController.text = dataPeriodeTerakhir[0]['periode'];
      }
    });
  }

  @override
  void initState() {
    super.initState();
    if (widget.formData['tanggal'] != null) {
      _tanggalController.text = widget.formData['tanggal'];
    }

    if (widget.formData['notes'] != null) {
      _catatanController.text = widget.formData['notes'] ?? '';
    }

    DateTime dtNow = DateTime.now();
    String mulaiTanggal = DateFormat('yyyy-MM-01').format(dtNow);
    String sampaiTanggal = DateFormat('yyyy-MM-dd').format(dtNow);

    _tanggalController.text = sampaiTanggal;
    _mulaiTanggalController.text = mulaiTanggal;
    _sampaiTanggalController.text = sampaiTanggal;

    _getPenjualanOpen();
    _getPeriodeTerakhir();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
        color: const Color(0xFFEBEBEB),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Card(
            child: Container(
              padding: CustomTheme().padding('card'),
              child: Column(
                children: [
                  FormGroup(
                    label: 'Tgl. Proses Tutup Buku',
                    formControl: TextFormField(
                      controller: _tanggalController,
                      style: const TextStyle(
                        fontSize: 16,
                      ),
                      decoration: CustomTheme().inputDateDecoration(),
                      keyboardType: TextInputType.datetime,
                      readOnly: true,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Tgl. Proses Tutup Buku is required';
                        }
                        return null;
                      },
                    ),
                    req: true,
                  ),
                  CustomTheme().vGap('xl'),
                  FormDropdown(
                    label: 'Tutup Buku Berdasarkan',
                    options: tipeTutupBukuOption,
                    onChange: (value) {
                      setState(() {
                        widget.formData['tipe_tutup_buku'] = value;
                        if (value == 'Periode') {
                          _getPenjualanOpen();
                        } else {
                          _getPermintaanTutupBukuOpen();
                        }
                      });
                    },
                    selectedValue: widget.formData['tipe_tutup_buku'],
                    req: true,
                  ),
                  CustomTheme().vGap('xl'),
                  FormGroup(
                    label: 'Periode Penjualan Dari',
                    formControl: TextFormField(
                      controller: _mulaiTanggalController,
                      style: const TextStyle(
                        fontSize: 16,
                      ),
                      decoration: CustomTheme().inputDateDecoration(),
                      keyboardType: TextInputType.datetime,
                      readOnly: true,
                      onTap: () async {
                        DateTime? pickedDate = await showDatePicker(
                          context: context,
                          initialDate: DateFormat('yyyy-MM-dd')
                              .parse(_mulaiTanggalController.text),
                          firstDate: dataPeriodeTerakhir.isNotEmpty
                              ? DateFormat('yyyy-MM-dd')
                                  .parse(_mulaiTanggalController.text)
                              : DateTime(2024),
                          lastDate: DateFormat('yyyy-MM-dd')
                              .parse(_sampaiTanggalController.text),
                          builder: (context, child) {
                            return Theme(
                              data: ThemeData.light().copyWith(
                                colorScheme: ColorScheme.light(
                                  primary: CustomTheme().colors('base'),
                                  onPrimary: Colors.white,
                                  onSurface: Colors.black87,
                                ),
                              ),
                              child: child!,
                            );
                          },
                        );

                        if (pickedDate != null) {
                          String formattedDate =
                              DateFormat('yyyy-MM-dd').format(pickedDate);
                          setState(() {
                            _mulaiTanggalController.text = formattedDate;
                            widget.onHandleChangeInput(
                                'mulai_tanggal', formattedDate);

                            if (widget.formData['tipe_tutup_buku'] ==
                                'Periode') {
                              _getPenjualanOpen();
                            } else {
                              _getPermintaanTutupBukuOpen();
                            }
                          });
                        }
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Tanggal is required';
                        }
                        return null;
                      },
                    ),
                    req: true,
                  ),
                  CustomTheme().vGap('xl'),
                  FormGroup(
                    label: 'Periode Penjualan Sampai',
                    formControl: TextFormField(
                      controller: _sampaiTanggalController,
                      style: const TextStyle(
                        fontSize: 16,
                      ),
                      decoration: CustomTheme().inputDateDecoration(),
                      keyboardType: TextInputType.datetime,
                      readOnly: true,
                      onTap: () async {
                        DateTime? pickedDate = await showDatePicker(
                          context: context,
                          initialDate: DateFormat('yyyy-MM-dd')
                              .parse(_sampaiTanggalController.text),
                          firstDate: DateFormat('yyyy-MM-dd')
                              .parse(_mulaiTanggalController.text),
                          lastDate: DateTime.now(),
                          builder: (context, child) {
                            return Theme(
                              data: ThemeData.light().copyWith(
                                colorScheme: ColorScheme.light(
                                  primary: CustomTheme().colors('base'),
                                  onPrimary: Colors.white,
                                  onSurface: Colors.black87,
                                ),
                              ),
                              child: child!,
                            );
                          },
                        );

                        if (pickedDate != null) {
                          String formattedDate =
                              DateFormat('yyyy-MM-dd').format(pickedDate);
                          setState(() {
                            _sampaiTanggalController.text = formattedDate;
                            widget.onHandleChangeInput(
                                'sampai_tanggal', formattedDate);
                            if (widget.formData['tipe_tutup_buku'] ==
                                'Periode') {
                              _getPenjualanOpen();
                            } else {
                              _getPermintaanTutupBukuOpen();
                            }
                          });
                        }
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Tanggal is required';
                        }
                        return null;
                      },
                    ),
                    req: true,
                  ),
                  CustomTheme().vGap('xl'),
                  FormGroupTextMultiline(
                    label: 'Catatan',
                    formControl: TextFormField(
                      controller: _catatanController,
                      style: const TextStyle(
                        fontSize: 16,
                      ),
                      decoration: CustomTheme().inputDecoration(),
                      keyboardType: TextInputType.multiline,
                      minLines: 4,
                      maxLines: 8,
                      onChanged: (value) {
                        setState(() {
                          _catatanController.text = value.toString();
                          widget.onHandleChangeInput('notes', value);
                        });
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ));
  }
}

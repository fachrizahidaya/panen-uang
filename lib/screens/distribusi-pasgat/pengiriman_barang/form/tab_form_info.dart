import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:panen_uang_app/components/form/form_group.dart';
import 'package:panen_uang_app/components/form/form_group_text_multiline.dart';
import 'package:panen_uang_app/components/form/form_select.dart';
import 'package:panen_uang_app/components/form/select_dialog.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/models/master-data/pasgat.dart';
import 'package:provider/provider.dart';

class TabFormInfo extends StatefulWidget {
  // ignore: prefer_typing_uninitialized_variables
  final formData;
  // ignore: prefer_typing_uninitialized_variables
  final pasgatOption;
  // ignore: prefer_typing_uninitialized_variables
  final kurirOption;
  // ignore: prefer_typing_uninitialized_variables
  final onHandleChangeInput;
  const TabFormInfo(
      {super.key,
      this.formData,
      this.pasgatOption,
      this.kurirOption,
      this.onHandleChangeInput});

  @override
  State<TabFormInfo> createState() => _TabFormInfoState();
}

class _TabFormInfoState extends State<TabFormInfo> {
  final TextEditingController _tanggalController = TextEditingController();
  final TextEditingController _tanggalPengirimanController =
      TextEditingController();
  final TextEditingController _catatanController = TextEditingController();
  final TextEditingController _alamatPengirimanController =
      TextEditingController();
  late List<dynamic> dataPasgat = [];

  Future<void> _getDataPasgat(pasgatId) async {
    await Provider.of<PasgatService>(context, listen: false)
        .getDataView(pasgatId.toString());
    // ignore: use_build_context_synchronously
    final result = Provider.of<PasgatService>(context, listen: false).dataView;

    setState(() {
      dataPasgat = result;
      widget.formData['alamat_pengiriman'] = dataPasgat[0]['alamat'];
      _alamatPengirimanController.text = dataPasgat[0]['alamat'];
    });
  }

  @override
  void initState() {
    super.initState();
    if (widget.formData['tanggal'] != null) {
      _tanggalController.text = widget.formData['tanggal'];
    }
    if (widget.formData['tanggal_pengiriman'] != null) {
      _tanggalPengirimanController.text = widget.formData['tanggal_pengiriman'];
    }

    if (widget.formData['notes'] != null) {
      _catatanController.text = widget.formData['notes'] ?? '';
    }
    if (widget.formData['alamat_pengiriman'] != null) {
      _alamatPengirimanController.text =
          widget.formData['alamat_pengiriman'] ?? '';
    }
  }

  @override
  void dispose() {
    // Dispose of the controller to free up resources
    _tanggalController.dispose();
    _tanggalPengirimanController.dispose();
    _catatanController.dispose();
    _alamatPengirimanController.dispose();
    super.dispose();
  }

  _selectItem() {
    showModalBottomSheet(
      context: context,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(16),
        ),
      ),
      backgroundColor: Colors.white,
      isScrollControlled: true,
      builder: (BuildContext context) {
        return SelectDialog(
            label: 'Pasgat',
            options: widget.pasgatOption,
            selected: widget.formData['pasgat_id'].toString(),
            handleChangeValue: (e) {
              setState(() {
                widget.formData['pasgat_id'] = e['value'].toString();
                widget.formData['nama_pasgat'] = e['label'].toString();
              });
              _getDataPasgat(e['value'].toString());
            });
      },
    );
  }

  _selectKurir() {
    showModalBottomSheet(
      context: context,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(16),
        ),
      ),
      backgroundColor: Colors.white,
      isScrollControlled: true,
      builder: (BuildContext context) {
        return SelectDialog(
            label: 'Kurir',
            options: widget.kurirOption,
            selected: widget.formData['kurir_id'].toString(),
            handleChangeValue: (e) {
              setState(() {
                widget.formData['kurir_id'] = e['value'].toString();
                widget.formData['nama_kurir'] = e['label'].toString();
              });
            });
      },
    );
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
                    label: 'Tanggal',
                    formControl: TextFormField(
                      controller: _tanggalController,
                      style: const TextStyle(
                        fontSize: 16,
                      ),
                      decoration: CustomTheme().inputDateDecoration(),
                      keyboardType: TextInputType.datetime,
                      readOnly:
                          true, //set it true, so that user will not able to edit text
                      onTap: () async {
                        DateTime? pickedDate = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2101),
                          builder: (context, child) {
                            return Theme(
                              data: ThemeData.light().copyWith(
                                colorScheme: ColorScheme.light(
                                  primary: CustomTheme()
                                      .colors('base'), // <-- SEE HERE
                                  onPrimary: Colors.white, // <-- SEE HERE
                                  onSurface: Colors.black87, // <-- SEE HERE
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
                            _tanggalController.text = formattedDate;
                            widget.onHandleChangeInput(
                                'tanggal', formattedDate);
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
                  // FormDropdown(
                  //   label: 'Pasgat',
                  //   options: widget.pasgatOption,
                  //   onChange: (value) {
                  //     setState(() {
                  //       widget.formData['pasgat_id'] = value;
                  //       _getDataPasgat(value.toString());
                  //     });
                  //   },
                  //   selectedValue: widget.formData['pasgat_id'],
                  //   req: true,
                  // ),
                  FormSelect(
                    label: 'Pasgat',
                    onTap: () => _selectItem(),
                    selectedLabel:
                        widget.formData['nama_pasgat']?.toString() ?? '',
                    selectedValue:
                        widget.formData['pasgat_id']?.toString() ?? '',
                    required: true,
                  ),
                  CustomTheme().vGap('xl'),
                  FormGroupTextMultiline(
                    label: 'Alamat Pengiriman',
                    formControl: TextFormField(
                      controller: _alamatPengirimanController,
                      style: const TextStyle(
                        fontSize: 16,
                      ),
                      decoration: CustomTheme().inputDecoration(),
                      keyboardType: TextInputType.multiline,
                      minLines: 4,
                      maxLines: 8,
                      onChanged: (value) {
                        setState(() {
                          _alamatPengirimanController.text = value.toString();
                          widget.onHandleChangeInput(
                              'alamat_pengiriman', value);
                        });
                      },
                    ),
                    req: true,
                  ),
                  CustomTheme().vGap('xl'),
                  FormGroup(
                    label: 'Tgl. Pengiriman',
                    formControl: TextFormField(
                      controller: _tanggalPengirimanController,
                      style: const TextStyle(
                        fontSize: 16,
                      ),
                      decoration: CustomTheme().inputDateDecoration(),
                      keyboardType: TextInputType.datetime,
                      readOnly:
                          true, //set it true, so that user will not able to edit text
                      onTap: () async {
                        DateTime? pickedDate = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2101),
                          builder: (context, child) {
                            return Theme(
                              data: ThemeData.light().copyWith(
                                colorScheme: ColorScheme.light(
                                  primary: CustomTheme()
                                      .colors('base'), // <-- SEE HERE
                                  onPrimary: Colors.white, // <-- SEE HERE
                                  onSurface: Colors.black87, // <-- SEE HERE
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
                            _tanggalPengirimanController.text = formattedDate;
                            widget.onHandleChangeInput(
                                'tanggal_pengiriman', formattedDate);
                          });
                        }
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Tanggal pengiriman is required';
                        }
                        return null;
                      },
                    ),
                    req: true,
                  ),
                  CustomTheme().vGap('xl'),
                  // FormDropdown(
                  //   label: 'Kurir',
                  //   options: widget.kurirOption,
                  //   onChange: (value) {
                  //     setState(() {
                  //       widget.formData['kurir_id'] = value;
                  //     });
                  //   },
                  //   selectedValue: widget.formData['kurir_id'],
                  // ),
                  FormSelect(
                    label: 'Kurir',
                    onTap: () => _selectKurir(),
                    selectedLabel:
                        widget.formData['nama_kurir']?.toString() ?? '',
                    selectedValue:
                        widget.formData['kurir_id']?.toString() ?? '',
                    required: true,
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

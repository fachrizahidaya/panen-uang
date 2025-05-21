import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:panen_uang_app/components/form/form_dropdown.dart';
import 'package:panen_uang_app/components/form/form_group.dart';
import 'package:panen_uang_app/components/form/form_group_text_multiline.dart';
import 'package:panen_uang_app/components/form/form_input_text.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/models/persediaan/item_transfer_provider.dart';

class TabInformation extends StatefulWidget {
  // ignore: prefer_typing_uninitialized_variables
  final formData;
  // ignore: prefer_typing_uninitialized_variables
  final onHandleChangeInput;
  const TabInformation({super.key, this.formData, this.onHandleChangeInput});

  @override
  State<TabInformation> createState() => _TabInformationState();
}

class _TabInformationState extends State<TabInformation> {
  final ItemTransferProviderService _itemTransferService =
      ItemTransferProviderService();
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  final TextEditingController _gudangSumberController = TextEditingController();
  final TextEditingController _gudangTujuanController = TextEditingController();

  late List<dynamic> pemindahanOption = [];
  late String gudangSumberName = '';
  late String gudangTujuanName = '';

  Future<void> _getPemindahan() async {
    try {
      // final result =
      //     // ignore: use_build_context_synchronously
      //     Provider.of<ItemTransferProviderService>(context, listen: false)
      //         .dataListOption;
      await _itemTransferService.getDataOption();
      setState(() {
        pemindahanOption = _itemTransferService.dataListOption;
      });
    } catch (e) {
      throw Exception("Error fetching item transfer option: $e");
    }
  }

  Future<void> _getBarangOption(pemindahanId) async {
    try {
      // await Provider.of<ItemTransferProviderService>(context, listen: false)
      //     .getDataView(pemindahanId.toString());

      await _itemTransferService.getDataView(pemindahanId);

      final List<dynamic> tempBarang =
          // ignore: use_build_context_synchronously
          _itemTransferService.dataView;
      // Provider.of<ItemTransferProviderService>(context, listen: false)
      //     .dataView;

      setState(() {
        widget.formData['barang'] = tempBarang[0]['detail'];
      });
    } catch (e) {
      throw Exception("Error get gudang tujuan option: $e");
    }
  }

  Future<void> _getGudangSumberOption(pemindahanId) async {
    try {
      // await Provider.of<ItemTransferProviderService>(context, listen: false)
      //     .getDataView(pemindahanId.toString());

      await _itemTransferService.getDataView(pemindahanId);

      final List<dynamic> tempGudangSumber =
          // ignore: use_build_context_synchronously
          _itemTransferService.dataView;
      // Provider.of<ItemTransferProviderService>(context, listen: false)
      //     .dataView;

      setState(() {
        widget.formData['gudang_sumber_id'] =
            tempGudangSumber[0]['gudang_sumber_id'].toString();
        _gudangSumberController.text =
            tempGudangSumber[0]['gudang_sumber']['nama'];
        gudangSumberName = tempGudangSumber[0]['gudang_sumber']['nama'];
        widget.onHandleChangeInput('gudang_sumber_id',
            tempGudangSumber[0]['gudang_sumber_id'].toString());
      });
    } catch (e) {
      throw Exception("Error get gudang sumber option: $e");
    }
  }

  Future<void> _getGudangTujuanOption(pemindahanId) async {
    try {
      // await Provider.of<ItemTransferProviderService>(context, listen: false)
      //     .getDataView(pemindahanId.toString());

      await _itemTransferService.getDataView(pemindahanId);

      final List<dynamic> tempGudangTujuan =
          // ignore: use_build_context_synchronously
          _itemTransferService.dataView;
      // Provider.of<ItemTransferProviderService>(context, listen: false)
      //     .dataView;

      setState(() {
        widget.formData['gudang_tujuan_id'] =
            tempGudangTujuan[0]['gudang_tujuan_id'].toString();

        _gudangTujuanController.text =
            tempGudangTujuan[0]['gudang_tujuan']['nama'];
        gudangTujuanName = tempGudangTujuan[0]['gudang_tujuan']['nama'];
        widget.onHandleChangeInput('gudang_tujuan_id',
            tempGudangTujuan[0]['gudang_tujuan_id'].toString());
      });
    } catch (e) {
      throw Exception("Error get gudang tujuan option: $e");
    }
  }

  @override
  void initState() {
    super.initState();
    _getPemindahan();
    if (widget.formData['tanggal'] != null) {
      _dateController.text = widget.formData['tanggal'];
    }

    if (widget.formData['catatan'] != null) {
      _noteController.text = widget.formData['catatan'] ?? '';
    }
    // if (widget.formData['gudang_sumber_id'] != null) {
    //   _gudangSumberController.text = widget.formData['gudang_sumber_id'] ?? '';
    // }
    // if (widget.formData['gudang_tujuan_id'] != null) {
    //   _gudangTujuanController.text = widget.formData['gudang_tujuan_id'] ?? '';
    // }

    // _getGudangSumberOption(widget.formData['gudang_sumber_id']);
    // _getGudangTujuanOption(widget.formData['gudang_tujuan_id']);
    // _getBarangOption(widget.formData['detail']);
    if (widget.formData['pemindahan_barang_id'] != null) {
      String id = widget.formData['pemindahan_barang_id'].toString();
      _getBarangOption(id);
      _getGudangSumberOption(id);
      _getGudangTujuanOption(id);
    }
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
                  CustomTheme().vGap('xl'),
                  FormGroup(
                    label: 'Tanggal',
                    formControl: TextFormField(
                      controller: _dateController,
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
                            _dateController.text = formattedDate;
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
                  FormDropdown(
                      label: 'Pemindahan',
                      options: pemindahanOption,
                      onChange: (value) {
                        setState(() {
                          widget.onHandleChangeInput(
                              'pemindahan_barang_id', value);
                          _getBarangOption(value.toString());
                          _getGudangSumberOption(value.toString());
                          _getGudangTujuanOption(value.toString());
                        });
                      },
                      selectedValue: widget.formData['pemindahan_barang_id'],
                      req: true),
                  CustomTheme().vGap('xl'),
                  FormInputText(
                    label: 'Gudang Sumber',
                    fieldName: gudangSumberName,
                    formController: _gudangSumberController,
                    onChange: (value) {
                      setState(() {
                        _gudangSumberController.text = value.toString();
                        widget.onHandleChangeInput('gudang_sumber_id', value);
                      });
                    },
                    disabled: true,
                  ),
                  CustomTheme().vGap('xl'),
                  FormInputText(
                    label: 'Gudang Tujuan',
                    fieldName: gudangTujuanName,
                    formController: _gudangTujuanController,
                    onChange: (value) {
                      setState(() {
                        _gudangTujuanController.text = value.toString();
                        widget.onHandleChangeInput('gudang_tujuan_id', value);
                      });
                    },
                    disabled: true,
                  ),
                  CustomTheme().vGap('xl'),
                  FormGroupTextMultiline(
                    label: 'Catatan',
                    formControl: TextFormField(
                      controller: _noteController,
                      style: const TextStyle(
                        fontSize: 16,
                      ),
                      decoration: CustomTheme().inputDecoration(),
                      keyboardType: TextInputType.multiline,
                      minLines: 4,
                      maxLines: 8,
                      onChanged: (value) {
                        setState(() {
                          _noteController.text = value.toString();
                          widget.onHandleChangeInput('catatan', value);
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

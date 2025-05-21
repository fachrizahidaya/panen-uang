import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:panen_uang_app/components/form/form_dropdown.dart';
import 'package:panen_uang_app/components/form/form_group.dart';
import 'package:panen_uang_app/components/form/form_group_text_multiline.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/models/pembelian/supplier.dart';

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
  final SupplierService _supplierService = SupplierService();
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _overdueController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _documentSupplierController =
      TextEditingController();

  late List<dynamic> supplierOption = [];

  Future<void> _fetchSupplierOption() async {
    try {
      await _supplierService.fetchOption(isInitialLoad: true);
      setState(() {
        supplierOption = _supplierService.listOption;
      });
    } catch (e) {
      throw Exception("Error fetching supplier option: $e");
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchSupplierOption();
    if (widget.formData['tanggal'] != null) {
      _dateController.text = widget.formData['tanggal'];
    }

    if (widget.formData['jatuh_tempo'] != null) {
      _overdueController.text = widget.formData['jatuh_tempo'];
    }

    if (widget.formData['alamat_pemasok'] != null) {
      _addressController.text = widget.formData['alamat_pemasok'];
    }

    if (widget.formData['notes'] != null) {
      _noteController.text = widget.formData['notes'] ?? '';
    }

    if (widget.formData['no_faktur_pemasok'] != null) {
      _documentSupplierController.text =
          widget.formData['no_faktur_pemasok'] ?? '';
    }

    if (widget.formData['no_pesanan'] != null) {
      _documentSupplierController.text = widget.formData['no_pesanan'] ?? '';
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
                  FormDropdown(
                    label: 'Pemasok',
                    options: supplierOption,
                    onChange: (value) {
                      setState(() {
                        widget.onHandleChangeInput('pemasok_id', value);
                      });
                    },
                    selectedValue: widget.formData['pemasok_id'],
                    req: true,
                  ),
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
                  FormGroup(
                    label: 'Jatuh Tempo',
                    formControl: TextFormField(
                      controller: _overdueController,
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
                            _overdueController.text = formattedDate;
                            widget.onHandleChangeInput(
                                'jatuh_tempo', formattedDate);
                          });
                        }
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Jatuh Tempo is required';
                        }
                        return null;
                      },
                    ),
                    req: true,
                  ),
                  CustomTheme().vGap('xl'),
                  FormGroupTextMultiline(
                    label: 'No. Dari Pemasok',
                    formControl: TextFormField(
                      controller: _documentSupplierController,
                      style: const TextStyle(
                        fontSize: 16,
                      ),
                      decoration: CustomTheme().inputDecoration(),
                      keyboardType: TextInputType.multiline,
                      minLines: 4,
                      maxLines: 8,
                      onChanged: (value) {
                        setState(() {
                          _documentSupplierController.text = value.toString();
                          widget.onHandleChangeInput(
                              'no_faktur_pemasok', value);
                          widget.onHandleChangeInput('no_pesanan', value);
                        });
                      },
                    ),
                    req: true,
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
                          widget.onHandleChangeInput('notes', value);
                        });
                      },
                    ),
                  ),
                  CustomTheme().vGap('xl'),
                  FormGroupTextMultiline(
                    label: 'Alamat Pemasok',
                    formControl: TextFormField(
                      controller: _addressController,
                      style: const TextStyle(
                        fontSize: 16,
                      ),
                      decoration: CustomTheme().inputDecoration(),
                      keyboardType: TextInputType.multiline,
                      minLines: 4,
                      maxLines: 8,
                      onChanged: (value) {
                        setState(() {
                          _addressController.text = value.toString();
                          widget.onHandleChangeInput('alamat_pemasok', value);
                        });
                      },
                    ),
                    req: true,
                  ),
                ],
              ),
            ),
          ),
        ));
  }
}

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:panen_uang_app/components/form/form_group.dart';
import 'package:panen_uang_app/components/form/form_group_text_multiline.dart';
import 'package:panen_uang_app/components/form/form_select.dart';
import 'package:panen_uang_app/components/form/select_dialog.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/models/persediaan/warehouse.dart';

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
  final WarehouseService _warehouseService = WarehouseService();
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  late List<dynamic> warehouseOption = [];
  late List<dynamic> itemWarehouseFromOption = [];
  late List<dynamic> itemWarehouseToOption = [];

  Map<String, dynamic> itemDataWarehouseFrom = {
    'value': '',
    'label': '',
  };

  Map<String, dynamic> itemDataWarehouseTo = {
    'value': '',
    'label': '',
  };

  Future<void> _fetchWarehouseOption() async {
    try {
      await _warehouseService.fetchOption(isInitialLoad: true);
      setState(() {
        warehouseOption = _warehouseService.listOption
            .map((item) => {
                  'label': item['label'],
                  'value': item['value'].toString(),
                })
            .toList();
      });
    } catch (e) {
      throw Exception("Error fetching warehouse option: $e");
    }
  }

  Future<void> _fetchItemWarehouseFromOption() async {
    try {
      await _warehouseService.fetchOption(isInitialLoad: true);
      setState(() {
        itemWarehouseFromOption = _warehouseService.listOption;
      });
    } catch (e) {
      throw Exception("Error fetching barang option: $e");
    }
  }

  Future<void> _fetchItemWarehouseToOption() async {
    try {
      await _warehouseService.fetchOption(isInitialLoad: true);
      setState(() {
        itemWarehouseToOption = _warehouseService.listOption;
      });
    } catch (e) {
      throw Exception("Error fetching barang option: $e");
    }
  }

  _selectItemWarehouseFrom() {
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
            label: 'Gudang Sumber',
            options: warehouseOption,
            selected: widget.formData['gudang_sumber_id'].toString(),
            handleChangeValue: (e) {
              setState(() {
                widget.formData['gudang_sumber_id'] = e['value'].toString();
                widget.formData['nama_gudang_sumber'] = e['label'].toString();
              });
            });
      },
    );
  }

  _selectItemWarehouseTo() {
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
            label: 'Gudang Tujuan',
            options: warehouseOption,
            selected: widget.formData['gudang_tujuan_id'].toString(),
            handleChangeValue: (e) {
              setState(() {
                widget.formData['gudang_tujuan_id'] = e['value'].toString();
                widget.formData['nama_gudang_tujuan'] = e['label'].toString();
              });
            });
      },
    );
  }

  @override
  void initState() {
    super.initState();
    _fetchWarehouseOption();
    _fetchItemWarehouseFromOption();
    _fetchItemWarehouseToOption();
    if (widget.formData['tanggal'] != null) {
      _dateController.text = widget.formData['tanggal'];
    }

    if (widget.formData['catatan'] != null) {
      _noteController.text = widget.formData['catatan'] ?? '';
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
                  // FormDropdown(
                  //   label: 'Gudang Sumber',
                  //   options: warehouseOption,
                  //   onChange: (value) {
                  //     setState(() {
                  //       widget.onHandleChangeInput('gudang_sumber_id', value);
                  //     });
                  //   },
                  //   selectedValue: widget.formData['gudang_sumber_id'],
                  //   req: true,
                  // ),
                  FormSelect(
                    label: 'Gudang Sumber',
                    onTap: () => _selectItemWarehouseFrom(),
                    selectedLabel:
                        widget.formData['nama_gudang_sumber']?.toString() ?? '',
                    selectedValue:
                        widget.formData['gudang_sumber_id']?.toString() ?? '',
                    required: true,
                  ),
                  CustomTheme().vGap('xl'),
                  // FormDropdown(
                  //   label: 'Gudang Tujuan',
                  //   options: warehouseOption,
                  //   onChange: (value) {
                  //     setState(() {
                  //       widget.onHandleChangeInput('gudang_tujuan_id', value);
                  //     });
                  //   },
                  //   selectedValue: widget.formData['gudang_tujuan_id'],
                  //   req: true,
                  // ),
                  FormSelect(
                    label: 'Gudang Tujuan',
                    onTap: () => _selectItemWarehouseTo(),
                    selectedLabel:
                        widget.formData['nama_gudang_tujuan']?.toString() ?? '',
                    selectedValue:
                        widget.formData['gudang_tujuan_id']?.toString() ?? '',
                    required: true,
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

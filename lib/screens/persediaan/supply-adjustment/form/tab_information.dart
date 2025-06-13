import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:panen_uang_app/components/form/form_group.dart';
import 'package:panen_uang_app/components/form/form_group_text_multiline.dart';
import 'package:panen_uang_app/components/form/form_select.dart';
import 'package:panen_uang_app/components/form/select_dialog.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/models/persediaan/user_category.dart';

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
  final UserCategoryService _userCategoryService = UserCategoryService();
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  late List<dynamic> userOption = [];
  late List<dynamic> itemOption = [];

  Map<String, dynamic> itemData = {
    'value': '',
    'label': '',
  };

  Future<void> _fetchUserOption() async {
    try {
      await _userCategoryService.getDataOption();
      setState(() {
        userOption = _userCategoryService.dataListOption
            .map((item) => {
                  'label': item['label'],
                  'value': item['value'].toString(), // force to String
                })
            .toList();
      });
    } catch (e) {
      throw Exception("Error fetching user option: $e");
    }
  }

  Future<void> _fetchItemOption() async {
    try {
      await _userCategoryService.fetchOption();
      setState(() {
        itemOption = _userCategoryService.listOption
            .map((item) => {
                  'label': item['label'],
                  'value': item['value'].toString(), // force to String
                })
            .toList();
      });
    } catch (e) {
      throw Exception("Error fetching barang option: $e");
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchUserOption();
    _fetchItemOption();
    if (widget.formData['tanggal'] != null) {
      _dateController.text = widget.formData['tanggal'];
    }

    if (widget.formData['catatan'] != null) {
      _noteController.text = widget.formData['catatan'] ?? '';
    }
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
            label: 'Penanggung Jawab',
            options: itemOption,
            selected: widget.formData['user_id'].toString(),
            handleChangeValue: (e) {
              setState(() {
                widget.formData['user_id'] = e['value'].toString();
                widget.formData['nama_user'] = e['label'].toString();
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
                  // FormDropdown(
                  //   label: 'Penanggung Jawab',
                  //   options: userOption,
                  //   onChange: (value) {
                  //     setState(() {
                  //       widget.onHandleChangeInput('user_id', value);
                  //     });
                  //   },
                  //   selectedValue: widget.formData['user_id'],
                  //   req: true,
                  // ),
                  FormSelect(
                    label: 'Penanggung Jawab',
                    onTap: () => _selectItem(),
                    selectedLabel:
                        widget.formData['nama_user']?.toString() ?? '',
                    selectedValue: widget.formData['user_id']?.toString() ?? '',
                    required: true,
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

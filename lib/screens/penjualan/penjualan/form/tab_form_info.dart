import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:panen_uang_app/components/form/form_group.dart';
import 'package:panen_uang_app/components/form/form_group_text_multiline.dart';
import 'package:panen_uang_app/components/theme.dart';

class TabFormInfo extends StatefulWidget {
  // ignore: prefer_typing_uninitialized_variables
  final formData;
  // ignore: prefer_typing_uninitialized_variables
  final onHandleChangeInput;
  const TabFormInfo({super.key, this.formData, this.onHandleChangeInput});

  @override
  State<TabFormInfo> createState() => _TabFormInfoState();
}

class _TabFormInfoState extends State<TabFormInfo> {
  final TextEditingController _tanggalController = TextEditingController();
  final TextEditingController _catatanController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.formData['tanggal'] != null) {
      _tanggalController.text = widget.formData['tanggal'];
    }

    if (widget.formData['notes'] != null) {
      _catatanController.text = widget.formData['notes'] ?? '';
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

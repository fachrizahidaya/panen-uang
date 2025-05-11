// import 'dart:io';

import 'package:flutter/material.dart';
// import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:panen_uang_app/components/button/custom_button.dart';
import 'package:panen_uang_app/components/button/custom_cancel_button.dart';

enum FieldType { text, dropdown, textArea, date, switchField, image }

class FormFieldData {
  final String label;
  final TextEditingController controller;
  final String hint;
  final TextInputType keyboardType;
  final List<String>? options;
  final bool isTextArea;
  final FieldType fieldType;
  final bool isRequired;
  String? selectedValue;
  DateTime? selectedDate;
  final int? selectedId;
  final bool isDisabled;
  final bool isAllowed;

  FormFieldData(
      {required this.label,
      required this.controller,
      required this.hint,
      this.keyboardType = TextInputType.text,
      this.options,
      this.isTextArea = false,
      this.fieldType = FieldType.text,
      this.isRequired = false,
      this.selectedValue,
      this.selectedId,
      this.selectedDate,
      this.isDisabled = false,
      this.isAllowed = false});
}

class DynamicFormScreen extends StatefulWidget {
  final List<FormFieldData> fields;
  final String title;
  final String submitLabel;
  final VoidCallback onSubmit;
  final VoidCallback? onDelete;
  final bool isLoading;
  final bool isDisabled;
  final bool isAllowed;

  const DynamicFormScreen(
      {super.key,
      required this.fields,
      required this.title,
      required this.submitLabel,
      required this.onSubmit,
      this.onDelete,
      required this.isLoading,
      this.isDisabled = false,
      this.isAllowed = false});

  @override
  State<DynamicFormScreen> createState() => _DynamicFormScreenState();
}

class _DynamicFormScreenState extends State<DynamicFormScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          if (widget.onDelete != null && widget.isAllowed)
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: widget.onDelete,
            ),
        ],
      ),
      backgroundColor: (Colors.white),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: ListView(
          children: [
            ...widget.fields.map((field) => _buildFormField(context, field)),
            const SizedBox(height: 20),
            if (widget.isAllowed)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Expanded(
                    child: CustomCancelButton(
                      label: 'Cancel',
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: CustomButton(
                      label: widget.submitLabel,
                      onPressed: widget.onSubmit,
                      isLoading: widget.isLoading,
                      disabled: widget.isDisabled,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildFormField(BuildContext context, FormFieldData field) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(field.label),
            if (field.isRequired)
              const Text(
                ' *',
                style: TextStyle(color: Colors.red),
              ),
          ],
        ),
        _buildField(context, field),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildField(BuildContext context, FormFieldData field) {
    switch (field.fieldType) {
      case FieldType.text:
        return _buildTextField(field);
      case FieldType.dropdown:
        return _buildDropdownField(field);
      case FieldType.textArea:
        return _buildTextAreaField(field);
      case FieldType.date:
        return _buildDateField(context, field);
      case FieldType.switchField:
        return _buildSwitchField(field);
      case FieldType.image:
        // return _buildImageField(context, field);
        throw UnimplementedError();
    }
  }

  Widget _buildTextField(FormFieldData field) {
    return StatefulBuilder(builder: (context, setState) {
      return Container(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              enabled: widget.isAllowed,
              controller: field.controller,
              keyboardType: field.keyboardType,
              decoration: InputDecoration(
                hintText: field.hint,
                border: const OutlineInputBorder(),
              ),
              validator: (value) {
                if (field.isRequired && (value == null || value.isEmpty)) {
                  return '${field.label} is required';
                }
                return null;
              },
              onChanged: (value) {
                setState(() {});
              },
            ),
            if (field.isRequired == true &&
                (field.controller.text.isEmpty ||
                    field.controller.text.trim().isEmpty))
              Text(
                '${field.label} is required',
                style: const TextStyle(color: Colors.red),
              ),
          ],
        ),
      );
    });
  }

  Widget _buildDropdownField(FormFieldData field) {
    return StatefulBuilder(builder: (context, setState) {
      return Container(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DropdownButtonFormField<String>(
              value: field.controller.text.isEmpty ||
                      field.controller.text.trim().isEmpty
                  ? null
                  : field.controller.text,
              onChanged: widget.isAllowed
                  ? (newValue) {
                      field.selectedValue = newValue;
                      field.controller.text = newValue ?? '';
                    }
                  : null,
              items: field.options
                  ?.map((option) => DropdownMenuItem<String>(
                        value: option,
                        child: Text(option),
                      ))
                  .toList(),
              isDense: true,
              decoration: InputDecoration(
                // labelText: field.hint,
                hintText: field.hint,
                border: const OutlineInputBorder(),
              ),
              validator: (value) {
                if (field.isRequired && (value == null || value.isEmpty)) {
                  return '${field.label} is required';
                }
                return null;
              },
            ),
            if (field.isRequired == true &&
                (field.controller.text.isEmpty ||
                    field.controller.text.trim().isEmpty))
              Text(
                '${field.label} is required',
                style: const TextStyle(color: Colors.red),
              ),
          ],
        ),
      );
    });
  }

  Widget _buildTextAreaField(FormFieldData field) {
    return StatefulBuilder(builder: (context, setState) {
      return Container(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              enabled: widget.isAllowed,
              controller: field.controller,
              keyboardType: field.keyboardType,
              maxLines: 5,
              minLines: 3,
              decoration: InputDecoration(
                hintText: field.hint,
                border: const OutlineInputBorder(),
              ),
              validator: (value) {
                if (field.isRequired == true &&
                    (value == null || value.isEmpty)) {
                  return '${field.label} is required';
                }
                return null;
              },
              onChanged: (value) {
                setState(() {});
              },
            ),
            if (field.isRequired == true &&
                (field.controller.text.isEmpty ||
                    field.controller.text.trim().isEmpty))
              Text(
                '${field.label} is required',
                style: const TextStyle(color: Colors.red),
              ),
          ],
        ),
      );
    });
  }

  Widget _buildDateField(BuildContext context, FormFieldData field) {
    return StatefulBuilder(builder: (context, setState) {
      return Container(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              enabled: widget.isAllowed,
              controller: field.controller,
              readOnly: true,
              decoration: InputDecoration(
                hintText: field.hint,
                border: const OutlineInputBorder(),
              ),
              onTap: () async {
                DateTime? pickedDate = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2100),
                );
                if (pickedDate != null) {
                  String formattedDate =
                      DateFormat('dd-MM-yyyy').format(pickedDate);
                  field.controller.text = formattedDate;
                  field.selectedDate = pickedDate;
                }
              },
            ),
            if (field.isRequired == true &&
                (field.controller.text.isEmpty ||
                    field.controller.text.trim().isEmpty))
              Text(
                '${field.label} is required',
                style: const TextStyle(color: Colors.red),
              ),
          ],
        ),
      );
    });
  }

  Widget _buildSwitchField(FormFieldData field) {
    bool isSwitched = field.controller.text == '1';

    return StatefulBuilder(
      builder: (context, setState) {
        return Container(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StatefulBuilder(builder: (context, setState) {
                return Switch(
                  value: isSwitched,
                  onChanged: (value) {
                    setState(() {
                      isSwitched = value;
                    });
                    field.controller.text = value.toString();
                  },
                );
              }),
              if (field.isRequired == true)
                Text(
                  '${field.label} is required',
                  style: const TextStyle(color: Colors.red),
                ),
            ],
          ),
        );
      },
    );
  }

  // Widget _buildImageField(BuildContext context, FormFieldData field) {
  //   return StatefulBuilder(
  //     builder: (BuildContext context, StateSetter setState) {
  //       return Container(
  //         padding: const EdgeInsets.only(bottom: 16),
  //         child: Column(
  //           crossAxisAlignment: CrossAxisAlignment.start,
  //           children: [
  //             // Text(field.label),
  //             const SizedBox(height: 8),
  //             InkWell(
  //               onTap: () async {
  //                 final picker = ImagePicker();
  //                 final pickedFile =
  //                     await picker.pickImage(source: ImageSource.gallery);
  //                 if (pickedFile != null) {
  //                   setState(() {
  //                     field.controller.text = pickedFile.path;
  //                   });
  //                 }
  //               },
  //               child: field.controller.text.isEmpty
  //                   ? Container(
  //                       height: 150,
  //                       width: double.infinity,
  //                       color: Colors.grey[300],
  //                       child: const Icon(Icons.add_a_photo, size: 50),
  //                     )
  //                   : Image.file(
  //                       File(field.controller.text),
  //                       height: 150,
  //                       width: double.infinity,
  //                       fit: BoxFit.cover,
  //                     ),
  //             ),
  //             const SizedBox(height: 8),
  //             if (field.isRequired == true)
  //               Text(
  //                 '${field.label} is required',
  //                 style: const TextStyle(color: Colors.red),
  //               ),
  //           ],
  //         ),
  //       );
  //     },
  //   );
  // }
}

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:panen_uang_app/components/button/custom_button.dart';
import 'package:panen_uang_app/components/button/custom_cancel_button.dart';

enum FieldType { text, dropdown, textArea, date, switchField, password }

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
  final bool isPassword;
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
      this.isPassword = false,
      this.selectedValue,
      this.selectedDate,
      this.isDisabled = false,
      this.isAllowed = false});
}

class DynamicFormBottomSheet extends StatefulWidget {
  final List<FormFieldData> fields;
  final String title;
  final String submitLabel;
  final VoidCallback onSubmit;
  final VoidCallback? onDelete;
  final bool isLoading;
  final bool isDisabled;
  final bool isAllowed;

  const DynamicFormBottomSheet(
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
  State<DynamicFormBottomSheet> createState() => _DynamicFormBottomSheetState();
}

class _DynamicFormBottomSheetState extends State<DynamicFormBottomSheet> {
  bool isFormValid = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                widget.title,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              if (widget.onDelete != null && widget.isAllowed)
                TextButton(
                  onPressed: widget.onDelete,
                  child: const Text(
                    'Delete',
                    style: TextStyle(color: Colors.red),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          ...widget.fields.map((field) => _buildFormField(context, field)),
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
                      disabled: widget
                          .isDisabled // Disable if form is invalid or loading
                      ),
                ),
              ],
            ),
        ],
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
        _buildField(context, field)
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
      case FieldType.password:
        return _buildPasswordField(field);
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
                  border: const OutlineInputBorder(
                    borderRadius: BorderRadius.all(
                      Radius.circular(8),
                    ),
                  ),
                ),
                validator: (value) {
                  if (field.isRequired == true &&
                      (value == null || value.isEmpty)) {
                    return '${field.label} is required';
                  }
                  return null;
                },
                onChanged: (value) {
                  // Trigger a rebuild to show/hide the required message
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
          ));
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
                value: field.controller.text.isEmpty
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
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                                maxWidth: 250), // Adjust as needed
                            child: Text(
                              option,
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          ),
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
          ));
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
          ));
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
                validator: (value) {
                  if (field.isRequired && (value == null || value.isEmpty)) {
                    return '${field.label} is required';
                  }
                  return null;
                },
                onTap: widget.isAllowed
                    ? () async {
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
                      }
                    : null,
              ),
              if (field.isRequired == true &&
                  (field.controller.text.isEmpty ||
                      field.controller.text.trim().isEmpty))
                Text(
                  '${field.label} is required',
                  style: const TextStyle(color: Colors.red),
                ),
            ],
          ));
    });
  }

  Widget _buildSwitchField(FormFieldData field) {
    bool isSwitched = field.controller.text == '1';

    return StatefulBuilder(builder: (context, setState) {
      return Container(
        padding: const EdgeInsets.only(bottom: 16),
        child: Container(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StatefulBuilder(builder: (context, setState) {
                  return Switch(
                      value: isSwitched,
                      onChanged: widget.isAllowed
                          ? (value) {
                              setState(() {
                                isSwitched = value;
                              });
                              field.controller.text = value ? '1' : '0';
                            }
                          : null);
                }),
                if (field.isRequired == true &&
                    (field.controller.text.isEmpty ||
                        field.controller.text.trim().isEmpty))
                  Text(
                    '${field.label} is required',
                    style: const TextStyle(color: Colors.red),
                  ),
              ],
            )),
      );
    });
  }

  Widget _buildPasswordField(FormFieldData field) {
    // Use a ValueNotifier to persist the state of isObscured
    final ValueNotifier<bool> isObscured = ValueNotifier<bool>(true);

    return StatefulBuilder(builder: (context, setState) {
      return Container(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ValueListenableBuilder<bool>(
              valueListenable: isObscured,
              builder: (context, value, _) {
                return TextFormField(
                  controller: field.controller,
                  keyboardType: field.keyboardType,
                  obscureText: value,
                  decoration: InputDecoration(
                    hintText: field.hint,
                    border: const OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(8)),
                    ),
                    suffixIcon: IconButton(
                      icon: Icon(
                        value ? Icons.visibility_off : Icons.visibility,
                        color: Colors.grey,
                      ),
                      onPressed: () {
                        isObscured.value = !value;
                      },
                    ),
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
                );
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
}

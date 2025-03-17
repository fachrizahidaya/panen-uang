import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/form/form_group.dart';
import 'package:panen_uang_app/components/theme.dart';

class FormInputText extends StatefulWidget {
  final TextEditingController? formController;
  final String label;
  final bool req;
  final String fieldName;
  final Function onChange;
  final bool? disabled;
  const FormInputText(
      {super.key,
      this.formController,
      required this.label,
      this.req = false,
      required this.fieldName,
      required this.onChange,
      this.disabled});

  @override
  State<FormInputText> createState() => _FormInputTextState();
}

class _FormInputTextState extends State<FormInputText> {
  @override
  Widget build(BuildContext context) {
    return FormGroup(
      label: widget.label,
      formControl: TextFormField(
        controller: widget.formController,
        style: const TextStyle(
          fontSize: 16,
        ),
        decoration: CustomTheme().inputDecoration(),
        keyboardType: TextInputType.text,
        validator: (value) {
          if (widget.req) {
            if (value == null || value.isEmpty) {
              return '${widget.label} is required';
            }
          }
          return null;
        },
        onSaved: (value) {
          widget.onChange(widget.fieldName, value!);
        },
      ),
      req: widget.req,
      disabled: widget.disabled,
    );
  }
}

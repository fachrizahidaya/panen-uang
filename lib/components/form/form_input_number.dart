import 'package:currency_text_input_formatter/currency_text_input_formatter.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:panen_uang_app/components/form/form_group.dart';
import 'package:panen_uang_app/components/theme.dart';

class FormInputNumber extends StatefulWidget {
  final TextEditingController? formController;
  final String label;
  final bool required;
  final String fieldName;
  final Function onChange;
  final bool? disabled;
  const FormInputNumber(
      {super.key,
      this.formController,
      required this.label,
      required this.required,
      required this.fieldName,
      required this.onChange,
      this.disabled});

  @override
  State<FormInputNumber> createState() => _FormInputNumberState();
}

class _FormInputNumberState extends State<FormInputNumber> {
  final CurrencyTextInputFormatter _textEditingFormatter =
      CurrencyTextInputFormatter.currency(
    locale: 'id',
    decimalDigits: 0,
    symbol: '',
  );

  @override
  Widget build(BuildContext context) {
    return FormGroup(
      label: widget.label,
      formControl: TextFormField(
        controller: widget.formController,
        style: const TextStyle(
          fontSize: 16,
        ),
        decoration: widget.disabled == true
            ? CustomTheme().inputDisableDecoration()
            : CustomTheme().inputDecoration(),
        inputFormatters: <TextInputFormatter>[_textEditingFormatter],
        keyboardType: TextInputType.number,
        validator: (value) {
          if (widget.required) {
            if (value == null || value.isEmpty) {
              return '${widget.label} is required';
            }
          }
          return null;
        },
        onChanged: (value) {
          widget.onChange(_textEditingFormatter.getUnformattedValue());
        },
      ),
      req: widget.required,
    );
  }
}

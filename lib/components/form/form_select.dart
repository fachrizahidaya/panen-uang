import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/form/form_group.dart';
import 'package:panen_uang_app/components/theme.dart';

class FormSelect extends StatefulWidget {
  final String label;
  // ignore: prefer_typing_uninitialized_variables
  final onTap;
  final String selectedLabel;
  final String selectedValue;
  final bool required;
  final bool? isDisabled;

  const FormSelect(
      {super.key,
      required this.label,
      required this.onTap,
      required this.selectedLabel,
      required this.selectedValue,
      required this.required,
      this.isDisabled});

  @override
  State<FormSelect> createState() => _FormSelectState();
}

class _FormSelectState extends State<FormSelect> {
  final TextEditingController _textEditingController = TextEditingController();
  @override
  Widget build(BuildContext context) {
    _textEditingController.text = widget.selectedValue;

    return FormGroup(
      label: widget.label,
      formControl: Stack(
        children: [
          TextFormField(
            enabled: widget.isDisabled == true ? false : true,
            controller: _textEditingController,
            decoration: CustomTheme().inputDecoration(),
            keyboardType: TextInputType.text,
            validator: (value) {
              if (widget.required && (value == null || value.isEmpty)) {
                return '${widget.label} is required';
              }
              return null;
            },
          ),
          Positioned(
            top: 0.5,
            left: 0.5,
            right: 0.5,
            child: GestureDetector(
              onTap: widget.isDisabled == true ? null : widget.onTap,
              child: Container(
                padding: const EdgeInsets.all(12),
                height: 47,
                width: double.infinity,
                decoration: CustomTheme().inputStaticDecorationRequired(),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(
                        widget.selectedLabel != ''
                            ? widget.selectedLabel
                            : 'Pilih ${widget.label}',
                      ),
                    ),
                    Icon(
                      Icons.arrow_drop_down,
                      size: 18,
                      color: CustomTheme().colors('base'),
                    )
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      req: widget.required,
    );
  }
}

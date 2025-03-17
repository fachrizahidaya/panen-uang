import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/form/form_group.dart';
import 'package:panen_uang_app/components/theme.dart';

class FormDropdown extends StatefulWidget {
  final String label;
  final List<dynamic> options;
  // ignore: prefer_typing_uninitialized_variables
  final onChange;
  // ignore: prefer_typing_uninitialized_variables
  final selectedValue;
  final bool req;
  const FormDropdown({
    super.key,
    required this.label,
    required this.options,
    required this.onChange,
    required this.selectedValue,
    this.req = false,
  });

  @override
  State<FormDropdown> createState() => _FormDropdownState();
}

class _FormDropdownState extends State<FormDropdown> {
  @override
  Widget build(BuildContext context) {
    return FormGroup(
      label: widget.label,
      formControl: DropdownButtonFormField(
        isDense: true,
        isExpanded: true,
        decoration: CustomTheme().inputDecoration(),
        dropdownColor: Colors.white,
        style: const TextStyle(
          fontSize: 16,
          color: Colors.black,
          fontWeight: FontWeight.w400,
          overflow: TextOverflow.ellipsis,
        ),
        value: widget.selectedValue,
        onChanged: (value) => widget.onChange(value),
        items: widget.options.isEmpty
            ? []
            : widget.options.map((item) {
                return DropdownMenuItem(
                  value: item['value'] ?? item['id'],
                  child: Text(
                    item['label'] ?? item['nomor'],
                  ),
                );
              }).toList(),
        validator: (value) {
          if (value == null || value == '') {
            return '${widget.label} is required';
          }
          return null;
        },
      ),
      req: widget.req,
    );
  }
}

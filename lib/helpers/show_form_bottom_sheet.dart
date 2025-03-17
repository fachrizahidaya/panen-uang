import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/form/dynamic_form_bottom_sheet.dart';

void showFormBottomSheet(
    {required BuildContext context,
    required List<FormFieldData> fields,
    required String title,
    required String submitLabel,
    required VoidCallback onSubmit,
    VoidCallback? onDelete,
    bool isLoading = false,
    bool isDisabled = false,
    bool isAllowed = false}) {
  showModalBottomSheet(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    isScrollControlled: true,
    builder: (context) => Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: DynamicFormBottomSheet(
        fields: fields,
        title: title,
        submitLabel: submitLabel,
        onSubmit: onSubmit,
        onDelete: onDelete,
        isLoading: isLoading,
        isDisabled: isDisabled,
        isAllowed: isAllowed,
      ),
    ),
  );
}

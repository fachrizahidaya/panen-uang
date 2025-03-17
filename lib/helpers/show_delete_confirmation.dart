import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/dialog/custom_confirmation_dialog.dart';

void showDeleteConfirmationDialog({
  required BuildContext context,
  int? index,
  required VoidCallback onConfirm,
  required String title,
  required String message,
  bool isLoading = false,
}) {
  showDialog(
    context: context,
    builder: (context) => CustomConfirmationDialog(
        title: title,
        message: message,
        onConfirm: onConfirm,
        onCancel: () => Navigator.pop(context),
        isLoading: isLoading),
  );
}

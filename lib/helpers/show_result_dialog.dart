import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/dialog/custom_alert_dialog.dart';

void showResultDialog(
    {required BuildContext context,
    required bool success,
    required String actionType,
    String? customMessage}) async {
  String title = success ? "Berhasil" : "Gagal";
  String defaultMessage;

  switch (actionType) {
    case 'add':
      defaultMessage =
          success ? 'Data berhasil disimpan' : 'Data gagal disimpan';
      break;
    case 'edit':
      defaultMessage =
          success ? 'Data berhasil disimpan' : 'Data gagal disimpan';
      break;
    case 'delete':
      defaultMessage = success ? 'Data berhasil dihapus' : 'Data gagal dihapus';
      break;
    default:
      defaultMessage = success ? 'Operasi berhasil' : 'Operasi gagal';
  }

  final message = customMessage ?? defaultMessage;

  if (context.mounted) {
    await showDialog(
      context: context,
      builder: (context) => CustomAlertDialog(
        title: title,
        message: message,
      ),
    );
  }
}

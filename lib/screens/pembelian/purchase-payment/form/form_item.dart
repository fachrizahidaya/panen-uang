import 'package:flutter/material.dart';

class FormItem extends StatefulWidget {
  // ignore: prefer_typing_uninitialized_variables
  final formData;
  // ignore: prefer_typing_uninitialized_variables
  final editBarang;
  const FormItem({super.key, this.editBarang, this.formData});

  @override
  State<FormItem> createState() => _FormItemState();
}

class _FormItemState extends State<FormItem> {
  @override
  Widget build(BuildContext context) {
    return const Placeholder();
  }
}

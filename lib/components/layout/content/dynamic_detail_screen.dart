import 'dart:io';

import 'package:flutter/material.dart';

enum FieldType { text, dropdown, textArea, date, switchField, image }

class FieldData {
  final String label;
  final String value;
  final FieldType fieldType;

  FieldData(
      {required this.label,
      required this.value,
      this.fieldType = FieldType.text});
}

class DynamicDetailScreen extends StatelessWidget {
  final List<FieldData> fields;
  final String title;

  const DynamicDetailScreen(
      {super.key, required this.fields, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: ListView(
          children: fields.map((field) => _buildField(field)).toList(),
        ),
      ),
    );
  }

  Widget _buildField(FieldData field) {
    switch (field.fieldType) {
      case FieldType.text:
      case FieldType.dropdown:
      case FieldType.textArea:
        return _buildTextField(field);
      case FieldType.date:
        return _buildDateField(field);
      case FieldType.switchField:
        return _buildSwitchField(field);
      case FieldType.image:
        return _buildImageField(field);
    }
  }

  Widget _buildTextField(FieldData field) {
    return Container(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(field.label,
              style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(field.value, style: const TextStyle(fontSize: 16)),
        ],
      ),
    );
  }

  Widget _buildDateField(FieldData field) {
    return Container(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(field.label,
              style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(
            field.value,
            style: const TextStyle(fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildSwitchField(FieldData field) {
    return Container(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Text(field.label,
              style: const TextStyle(fontWeight: FontWeight.bold)),
          const Spacer(),
          Switch(
            value: field.value == 'true',
            onChanged: null, // Disabled
          ),
        ],
      ),
    );
  }

  Widget _buildImageField(FieldData field) {
    return Container(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(field.label,
              style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          field.value.isEmpty
              ? Container(
                  height: 150,
                  width: double.infinity,
                  color: Colors.grey[300],
                  child: const Center(
                    child: Icon(Icons.image, size: 50),
                  ),
                )
              : Image.file(
                  File(field.value),
                  height: 150,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
        ],
      ),
    );
  }
}

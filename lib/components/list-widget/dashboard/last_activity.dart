import 'package:flutter/material.dart';
import 'package:panen_uang_app/helpers/helper.dart';
import 'package:panen_uang_app/models/dashboard/last_activity.dart';

class LastActivityListWidget extends StatelessWidget {
  final LastActivity activity;

  const LastActivityListWidget({super.key, required this.activity});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(),
        Text(
          activity.user ?? '-',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          "${activity.description}",
          style: const TextStyle(fontSize: 14, color: Colors.grey),
        ),
        const SizedBox(height: 8),
        Text(
          Helper().dateConvert(activity.date ?? ''),
          style: const TextStyle(fontSize: 14, color: Colors.grey),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

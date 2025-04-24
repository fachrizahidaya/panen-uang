import 'package:flutter/material.dart';
import 'package:panen_uang_app/helpers/helper.dart';
import 'package:panen_uang_app/models/dashboard/close_ledger.dart';

class CloseLedgerListWidget extends StatelessWidget {
  final CloseLedger ledger;

  const CloseLedgerListWidget({super.key, required this.ledger});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              ledger.pasgat ?? '-',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              Helper().dateConvert(ledger.date ?? ''),
              style: const TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          "${ledger.number}",
          style: const TextStyle(fontSize: 14, color: Colors.grey),
        ),
        Text(
          "${ledger.status}",
          style: const TextStyle(fontSize: 14, color: Colors.grey),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:panen_uang_app/helpers/helper.dart';
import 'package:panen_uang_app/models/dashboard/pasgat_distribution.dart';

class PasgatDistributionListWidget extends StatelessWidget {
  final PasgatDistribution pasgat;

  const PasgatDistributionListWidget({super.key, required this.pasgat});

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
              pasgat.type ?? '-',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              Helper().dateConvert(pasgat.date ?? ''),
              style: const TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          "${pasgat.number}",
          style: const TextStyle(fontSize: 14, color: Colors.grey),
        ),
        Text(
          "${pasgat.status}",
          style: const TextStyle(fontSize: 14, color: Colors.grey),
        ),
      ],
    );
  }
}

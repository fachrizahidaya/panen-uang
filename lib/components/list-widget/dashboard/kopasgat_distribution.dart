import 'package:flutter/material.dart';
import 'package:panen_uang_app/helpers/helper.dart';
import 'package:panen_uang_app/models/dashboard/kopasgat_distribution.dart';

class KopasgatDistributionListWidget extends StatelessWidget {
  final KopasgatDistribution kopasgat;

  const KopasgatDistributionListWidget({super.key, required this.kopasgat});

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
              kopasgat.type ?? '-',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              Helper().dateConvert(kopasgat.date ?? ''),
              style: const TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          "${kopasgat.number}",
          style: const TextStyle(fontSize: 14, color: Colors.grey),
        ),
        Text(
          "${kopasgat.status}",
          style: const TextStyle(fontSize: 14, color: Colors.grey),
        ),
      ],
    );
  }
}

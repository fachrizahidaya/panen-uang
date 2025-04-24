import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/badge.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/helpers/helper.dart';
import 'package:panen_uang_app/models/dashboard/latest_purchase.dart';

class LatestPurchaseListWidget extends StatelessWidget {
  final LatestPurchase purchase;

  const LatestPurchaseListWidget({super.key, required this.purchase});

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
              purchase.number ?? '-',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            CustomBadge(
              label: purchase.status.toString(),
              size: 'xs',
              bgColor: CustomTheme().statusColor(
                purchase.status.toString(),
              ),
              textColor: CustomTheme().statusTextColor(
                purchase.status.toString(),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(
            "${purchase.supplier}",
            style: const TextStyle(fontSize: 14, color: Colors.grey),
          ),
          Text(
            Helper().dateConvert(purchase.date ?? ''),
            style: const TextStyle(fontSize: 14, color: Colors.grey),
          ),
        ]),
        const SizedBox(height: 8),
        Row(mainAxisAlignment: MainAxisAlignment.end, children: [
          Text(Helper().currencyFormat(purchase.price),
              style: TextStyle(
                fontSize: CustomTheme().fontSize('lg'),
                fontWeight: CustomTheme().fontWeight('semibold'),
              )),
        ])
      ],
    );
  }
}

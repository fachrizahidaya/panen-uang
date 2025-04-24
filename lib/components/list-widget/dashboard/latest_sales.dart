import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/badge.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/helpers/helper.dart';
import 'package:panen_uang_app/models/dashboard/latest_sales.dart';

class LatestSalesListWidget extends StatelessWidget {
  final LatestSales sales;

  const LatestSalesListWidget({super.key, required this.sales});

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
              sales.number ?? '-',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            CustomBadge(
              label: sales.status.toString(),
              size: 'xs',
              bgColor: CustomTheme().statusColor(
                sales.status.toString(),
              ),
              textColor: CustomTheme().statusTextColor(
                sales.status.toString(),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(
            "${sales.pasgat}",
            style: const TextStyle(fontSize: 14, color: Colors.grey),
          ),
          Text(
            Helper().dateConvert(sales.date ?? ''),
            style: const TextStyle(fontSize: 14, color: Colors.grey),
          ),
        ]),
        const SizedBox(height: 8),
        Row(mainAxisAlignment: MainAxisAlignment.end, children: [
          Text(Helper().currencyFormat(sales.price),
              style: TextStyle(
                fontSize: CustomTheme().fontSize('lg'),
                fontWeight: CustomTheme().fontWeight('semibold'),
              )),
        ])
      ],
    );
  }
}

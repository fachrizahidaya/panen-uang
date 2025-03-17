import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/list-widget/dashboard/latest_purchase.dart';
import 'package:panen_uang_app/models/dashboard/latest_purchase.dart';
import 'package:provider/provider.dart';

class LatestPurchaseSection extends StatefulWidget {
  const LatestPurchaseSection({super.key});

  @override
  State<LatestPurchaseSection> createState() => _LatestPurchaseSectionState();
}

class _LatestPurchaseSectionState extends State<LatestPurchaseSection> {
  @override
  void initState() {
    super.initState();
    _fetchLatestPurchases();
  }

  Future<void> _fetchLatestPurchases() async {
    final latestPurchaseService =
        Provider.of<LatestPurchaseService>(context, listen: false);
    try {
      await latestPurchaseService.getDataList({});
    } catch (e) {
      throw Exception('Error fetching latest purchases: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LatestPurchaseService>(
      builder: (context, latestPurchaseService, child) {
        return Card(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Pembelian Terkini",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: latestPurchaseService.dataList.length > 1 ? 300 : 150,
                  child: latestPurchaseService.dataList.isEmpty
                      ? const Center(
                          child: Text(
                            "No Data",
                          ),
                        )
                      : ListView.builder(
                          // shrinkWrap: true,
                          itemCount: latestPurchaseService.dataList.length,
                          itemBuilder: (context, index) {
                            final purchaseData = latestPurchaseService
                                .dataList[index] as Map<String, dynamic>;
                            final purchase =
                                LatestPurchase.fromJson(purchaseData);
                            return LatestPurchaseListWidget(purchase: purchase);
                          },
                        ),
                )
              ],
            ),
          ),
        );
      },
    );
  }
}

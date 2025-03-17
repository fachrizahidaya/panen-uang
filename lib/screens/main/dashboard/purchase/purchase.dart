import 'package:flutter/material.dart';
import 'package:panen_uang_app/helpers/helper.dart';
import 'package:panen_uang_app/models/dashboard/purchase.dart';
import 'package:provider/provider.dart';

class Purchase extends StatefulWidget {
  const Purchase({super.key});

  @override
  State<Purchase> createState() => _PurchaseState();
}

class _PurchaseState extends State<Purchase> {
  @override
  void initState() {
    super.initState();
    _fetchAnnualData();
    _fetchMonthlyData();
  }

  Future<void> _fetchAnnualData() async {
    final purchaseService =
        Provider.of<PurchaseService>(context, listen: false);
    try {
      await purchaseService.fetchAnnualPurchase();
    } catch (e) {
      // ScaffoldMessenger.of(context).showSnackBar(
      //   SnackBar(content: Text('Error fetching purchase data: $e')),
      // );
      throw Exception('Error fetching purchase data: $e');
    }
  }

  Future<void> _fetchMonthlyData() async {
    final purchaseService =
        Provider.of<PurchaseService>(context, listen: false);
    try {
      await purchaseService.fetchMonthlyPurchase();
    } catch (e) {
      throw Exception('Error fetching purchase data: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PurchaseService>(
      builder: (context, purchaseService, child) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: purchaseService.isLoading
                    ? const CircularProgressIndicator()
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Pembelian",
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Tahunan",
                                style: TextStyle(
                                    fontSize: 16, color: Colors.grey[700]),
                              ),
                              Text(
                                "${purchaseService.startDate != null ? Helper().dateConvert(purchaseService.startDate) : ''} - ${purchaseService.endDate != null ? Helper().dateConvert(purchaseService.endDate) : ''}",
                                style: const TextStyle(
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Total",
                                style: TextStyle(
                                    fontSize: 16, color: Colors.grey[700]),
                              ),
                              Text(
                                "Rp ${Helper().numberFormat(purchaseService.totalPembelian)}",
                                style: const TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Lunas",
                                style: TextStyle(
                                    fontSize: 16, color: Colors.grey[700]),
                              ),
                              Text(
                                "Rp ${Helper().numberFormat(purchaseService.totalLunas)}",
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Belum Dibayar",
                                style: TextStyle(
                                    fontSize: 16, color: Colors.grey[700]),
                              ),
                              Text(
                                "Rp ${Helper().numberFormat(purchaseService.totalBelumDibayar)}",
                              ),
                            ],
                          ),
                          const SizedBox(
                              height:
                                  16), // Add some space before the monthly section
                          const Divider(),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Bulanan",
                                style: TextStyle(
                                    fontSize: 16, color: Colors.grey[700]),
                              ),
                              Text(
                                "${purchaseService.startMonth != null ? Helper().dateConvert(purchaseService.startMonth) : ''} - ${purchaseService.endMonth != null ? Helper().dateConvert(purchaseService.endMonth) : ''}",
                                style: const TextStyle(
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Total",
                                style: TextStyle(
                                    fontSize: 16, color: Colors.grey[700]),
                              ),
                              Text(
                                "Rp ${Helper().numberFormat(purchaseService.totalPembelianBulanan)}",
                                style: const TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Lunas",
                                style: TextStyle(
                                    fontSize: 16, color: Colors.grey[700]),
                              ),
                              Text(
                                "Rp ${Helper().numberFormat(purchaseService.totalLunasBulanan)}",
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Belum Dibayar",
                                style: TextStyle(
                                    fontSize: 16, color: Colors.grey[700]),
                              ),
                              Text(
                                "Rp ${Helper().numberFormat(purchaseService.totalBelumDibayarBulanan)}",
                              ),
                            ],
                          )
                        ],
                      ),
              ),
            )
          ],
        );
      },
    );
  }
}

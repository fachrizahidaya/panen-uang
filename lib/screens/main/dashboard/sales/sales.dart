import 'package:flutter/material.dart';
import 'package:panen_uang_app/helpers/helper.dart';
import 'package:panen_uang_app/models/dashboard/sales.dart';
import 'package:provider/provider.dart';

class Sales extends StatefulWidget {
  const Sales({super.key});

  @override
  State<Sales> createState() => _SalesState();
}

class _SalesState extends State<Sales> {
  @override
  void initState() {
    super.initState();
    _fetchAnnualData();
    _fetchMonthlyData();
  }

  Future<void> _fetchAnnualData() async {
    final salesService = Provider.of<SalesService>(context, listen: false);
    try {
      await salesService.fetchAnnualSales();
    } catch (e) {
      // ScaffoldMessenger.of(context).showSnackBar(
      //   SnackBar(content: Text('Error fetching sales data: $e')),
      // );
      throw Exception('Error fetching purchase data: $e');
    }
  }

  Future<void> _fetchMonthlyData() async {
    final salesService = Provider.of<SalesService>(context, listen: false);
    try {
      await salesService.fetchMonthlySales();
    } catch (e) {
      throw Exception('Error fetching purchase data: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SalesService>(
      builder: (context, salesService, child) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: salesService.isLoading
                    ? const CircularProgressIndicator()
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Penjualan",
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
                                "${salesService.startDate != null ? Helper().dateConvert(salesService.startDate) : ''} - ${salesService.endDate != null ? Helper().dateConvert(salesService.endDate) : ''}",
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
                                "Rp ${Helper().numberFormat(salesService.totalPenjualan)}",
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
                                "Rp ${Helper().numberFormat(salesService.totalLunas)}",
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
                                "Rp ${Helper().numberFormat(salesService.totalBelumDibayar)}",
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
                                "${salesService.startMonth != null ? Helper().dateConvert(salesService.startMonth) : ''} - ${salesService.endMonth != null ? Helper().dateConvert(salesService.endMonth) : ''}",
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
                                "Rp ${Helper().numberFormat(salesService.totalPenjualanBulanan)}",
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
                                "Rp ${Helper().numberFormat(salesService.totalLunasBulanan)}",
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
                                "Rp ${Helper().numberFormat(salesService.totalBelumDibayarBulanan)}",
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

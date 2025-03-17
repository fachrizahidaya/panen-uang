import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/list-widget/dashboard/latest_sales.dart';
import 'package:panen_uang_app/models/dashboard/latest_sales.dart';
import 'package:provider/provider.dart';

class LatestSalesSection extends StatefulWidget {
  const LatestSalesSection({super.key});

  @override
  State<LatestSalesSection> createState() => _LatestSalesSectionState();
}

class _LatestSalesSectionState extends State<LatestSalesSection> {
  @override
  void initState() {
    super.initState();
    _fetchLatestSales();
  }

  Future<void> _fetchLatestSales() async {
    final latestSalesService =
        Provider.of<LatestSalesService>(context, listen: false);
    try {
      await latestSalesService.getDataList({});
    } catch (e) {
      throw Exception('Error fetching latest sales: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LatestSalesService>(
      builder: (context, latestSalesService, child) {
        return Card(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Penjualan Terkini",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: latestSalesService.dataList.length > 1 ? 300 : 150,
                  child: latestSalesService.isLoading
                      ? const CircularProgressIndicator()
                      : latestSalesService.dataList.isEmpty
                          ? const Center(
                              child: Text(
                                "No Data",
                              ),
                            )
                          : ListView.builder(
                              // shrinkWrap: true,
                              itemCount: latestSalesService.dataList.length,
                              itemBuilder: (context, index) {
                                final salesData = latestSalesService
                                    .dataList[index] as Map<String, dynamic>;
                                final sales = LatestSales.fromJson(salesData);
                                return LatestSalesListWidget(sales: sales);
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

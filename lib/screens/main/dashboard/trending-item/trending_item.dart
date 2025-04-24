import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:panen_uang_app/models/dashboard/trending_item.dart';
import 'package:provider/provider.dart';

class TrendingItem extends StatefulWidget {
  const TrendingItem({super.key});

  @override
  State<TrendingItem> createState() => _TrendingItemState();
}

class _TrendingItemState extends State<TrendingItem> {
  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    final itemService =
        Provider.of<TrendingItemService>(context, listen: false);
    try {
      await itemService.fetchTrendingItem();
    } catch (e) {
      throw Exception('Error fetching item data: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TrendingItemService>(
        builder: (context, itemService, child) {
      String formattedStartDate = itemService.startDate != null
          ? DateFormat('dd MMM yyyy').format(itemService.startDate!)
          : 'No Date';
      String formattedEndDate = itemService.endDate != null
          ? DateFormat('dd MMM yyyy').format(itemService.endDate!)
          : 'No Date';

      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Card(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
              padding: const EdgeInsets.all(16),
              child: itemService.isLoading
                  ? const CircularProgressIndicator()
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Barang Terlaris',
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            Text(
                              '$formattedStartDate - $formattedEndDate',
                              style: const TextStyle(
                                  fontSize: 14, color: Colors.black54),
                            ),
                          ],
                        ),
                        const SizedBox(
                          height: 16,
                        ),
                        SizedBox(
                          height: 200,
                          child: itemService.barangList.isEmpty
                              ? const Center(
                                  child: Padding(
                                    padding: EdgeInsets.all(16.0),
                                    child: Text(
                                      'No data',
                                      style: TextStyle(
                                          fontSize: 16, color: Colors.black),
                                    ),
                                  ),
                                )
                              : BarChart(BarChartData(
                                  alignment: BarChartAlignment.center,
                                  groupsSpace: 32,
                                  titlesData: FlTitlesData(
                                    bottomTitles: AxisTitles(
                                        sideTitles: SideTitles(
                                            showTitles: true,
                                            getTitlesWidget: (value, meta) {
                                              int index = value.toInt();
                                              if (index >= 0 &&
                                                  index <
                                                      itemService
                                                          .barangList.length) {
                                                return SizedBox(
                                                  width:
                                                      50, // Adjust width to your chart layout
                                                  child: Text(
                                                    itemService
                                                            .barangList[index]
                                                        ['name'],
                                                    style: const TextStyle(
                                                        fontSize: 12),
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    maxLines: 1,
                                                    textAlign: TextAlign.center,
                                                  ),
                                                );
                                              }
                                              return const SizedBox.shrink();
                                            })),
                                    topTitles: const AxisTitles(
                                      sideTitles: SideTitles(showTitles: false),
                                    ),
                                    rightTitles: const AxisTitles(
                                      sideTitles: SideTitles(showTitles: false),
                                    ),
                                  ),
                                  gridData: const FlGridData(show: false),
                                  borderData: FlBorderData(
                                      border: const Border(
                                    top: BorderSide.none,
                                    right: BorderSide.none,
                                    bottom: BorderSide(color: Colors.black26),
                                  )),
                                  barGroups: itemService.barangList
                                      .asMap()
                                      .entries
                                      .map((entry) {
                                    int index = entry.key;
                                    Map<String, dynamic> item = entry.value;
                                    return BarChartGroupData(
                                        x: index,
                                        barRods: [
                                          BarChartRodData(
                                            toY: item['qty'].toDouble(),
                                            color: Colors.blue,
                                            width: 16,
                                            borderRadius:
                                                BorderRadius.circular(0),
                                          )
                                        ]);
                                  }).toList())),
                        )
                      ],
                    )),
        )
      ]);
    });
  }
}

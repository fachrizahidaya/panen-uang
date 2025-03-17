import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/list-widget/dashboard/kopasgat_distribution.dart';
import 'package:panen_uang_app/models/dashboard/kopasgat_distribution.dart';
import 'package:provider/provider.dart';

class KopasgatDistributionSection extends StatefulWidget {
  const KopasgatDistributionSection({super.key});

  @override
  State<KopasgatDistributionSection> createState() =>
      _KopasgatDistributionSectionState();
}

class _KopasgatDistributionSectionState
    extends State<KopasgatDistributionSection> {
  @override
  void initState() {
    super.initState();
    _fetchKopasgatDistribution();
  }

  Future<void> _fetchKopasgatDistribution() async {
    final kopasgatDistributionService =
        Provider.of<KopasgatDistributionService>(context, listen: false);
    try {
      await kopasgatDistributionService.getDataList({});
    } catch (e) {
      throw Exception('Error fetching latest kopasgat: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<KopasgatDistributionService>(
      builder: (context, kopasgatDistributionService, child) {
        return Card(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Distribusi - Kopasgat",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: kopasgatDistributionService.dataList.length > 1
                      ? 300
                      : 150,
                  child: kopasgatDistributionService.isLoading
                      ? const CircularProgressIndicator()
                      : kopasgatDistributionService.dataList.isEmpty
                          ? const Center(
                              child: Text(
                                "No Data",
                              ),
                            )
                          : ListView.builder(
                              // shrinkWrap: true,
                              itemCount:
                                  kopasgatDistributionService.dataList.length,
                              itemBuilder: (context, index) {
                                final kopasgatData = kopasgatDistributionService
                                    .dataList[index] as Map<String, dynamic>;
                                final kopasgat =
                                    KopasgatDistribution.fromJson(kopasgatData);
                                return KopasgatDistributionListWidget(
                                    kopasgat: kopasgat);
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

import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/list-widget/dashboard/pasgat_distribution.dart';
import 'package:panen_uang_app/models/dashboard/pasgat_distribution.dart';
import 'package:provider/provider.dart';

class PasgatDistributionSection extends StatefulWidget {
  const PasgatDistributionSection({super.key});

  @override
  State<PasgatDistributionSection> createState() =>
      _PasgatDistributionSectionState();
}

class _PasgatDistributionSectionState extends State<PasgatDistributionSection> {
  @override
  void initState() {
    super.initState();
    _fetchPasgatDistribution();
  }

  Future<void> _fetchPasgatDistribution() async {
    final pasgatDistributionService =
        Provider.of<PasgatDistributionService>(context, listen: false);
    try {
      await pasgatDistributionService.getDataList({});
    } catch (e) {
      throw Exception('Error fetching latest pasgat: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PasgatDistributionService>(
      builder: (context, pasgatDistributionService, child) {
        return Card(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Distribusi - Pasgat",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height:
                      pasgatDistributionService.dataList.length > 1 ? 300 : 150,
                  child: pasgatDistributionService.isLoading
                      ? const CircularProgressIndicator()
                      : pasgatDistributionService.dataList.isEmpty
                          ? const Center(
                              child: Text(
                                "No Data",
                              ),
                            )
                          : ListView.builder(
                              // shrinkWrap: true,
                              itemCount:
                                  pasgatDistributionService.dataList.length,
                              itemBuilder: (context, index) {
                                final pasgatData = pasgatDistributionService
                                    .dataList[index] as Map<String, dynamic>;
                                final pasgat =
                                    PasgatDistribution.fromJson(pasgatData);
                                return PasgatDistributionListWidget(
                                    pasgat: pasgat);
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

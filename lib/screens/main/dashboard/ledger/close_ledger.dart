import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/list-widget/dashboard/close_ledger.dart';
import 'package:panen_uang_app/models/dashboard/close_ledger.dart';
import 'package:provider/provider.dart';

class CloseLedgerSection extends StatefulWidget {
  const CloseLedgerSection({super.key});

  @override
  State<CloseLedgerSection> createState() => _CloseLedgerSectionState();
}

class _CloseLedgerSectionState extends State<CloseLedgerSection> {
  @override
  void initState() {
    super.initState();
    _fetchCloseLedger();
  }

  Future<void> _fetchCloseLedger() async {
    final kopasgatDistributionService =
        Provider.of<CloseLedgerService>(context, listen: false);
    try {
      await kopasgatDistributionService.getDataList({});
    } catch (e) {
      throw Exception('Error fetching latest ledger: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CloseLedgerService>(
      builder: (context, closeLedgerService, child) {
        return Card(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Permintaan Tutup Buku",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: closeLedgerService.dataList.length > 1 ? 300 : 150,
                  child: closeLedgerService.isLoading
                      ? const CircularProgressIndicator()
                      : closeLedgerService.dataList.isEmpty
                          ? const Center(
                              child: Text(
                                "No Data",
                              ),
                            )
                          : ListView.builder(
                              // shrinkWrap: true,
                              itemCount: closeLedgerService.dataList.length,
                              itemBuilder: (context, index) {
                                final kopasgatData = closeLedgerService
                                    .dataList[index] as Map<String, dynamic>;
                                final ledger =
                                    CloseLedger.fromJson(kopasgatData);
                                return CloseLedgerListWidget(ledger: ledger);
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

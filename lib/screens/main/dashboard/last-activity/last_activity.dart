import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/list-widget/dashboard/last_activity.dart';
import 'package:panen_uang_app/models/dashboard/last_activity.dart';
import 'package:provider/provider.dart';

class LastActivitySection extends StatefulWidget {
  const LastActivitySection({super.key});

  @override
  State<LastActivitySection> createState() => _LastActivitySectionState();
}

class _LastActivitySectionState extends State<LastActivitySection> {
  @override
  void initState() {
    super.initState();
    _fetchLastActivity();
  }

  Future<void> _fetchLastActivity() async {
    final lastActivityService =
        Provider.of<LastActivityService>(context, listen: false);
    try {
      await lastActivityService.getDataList({});
    } catch (e) {
      throw Exception('Error fetching last activity: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LastActivityService>(
      builder: (context, lastActivityService, child) {
        return Card(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Aktivitas Terakhir",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: lastActivityService.dataList.length > 1 ? 300 : 150,
                  child: lastActivityService.isLoading
                      ? const CircularProgressIndicator()
                      : lastActivityService.dataList.isEmpty
                          ? const Center(
                              child: Text(
                                "No Data",
                              ),
                            )
                          : ListView.builder(
                              // shrinkWrap: true,
                              itemCount: lastActivityService.dataList.length,
                              itemBuilder: (context, index) {
                                final activityData = lastActivityService
                                    .dataList[index] as Map<String, dynamic>;
                                final activity =
                                    LastActivity.fromJson(activityData);
                                return LastActivityListWidget(
                                    activity: activity);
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

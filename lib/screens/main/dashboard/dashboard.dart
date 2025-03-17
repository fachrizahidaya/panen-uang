import 'package:flutter/material.dart';
import 'package:panen_uang_app/providers/user_provider.dart';
import 'package:panen_uang_app/screens/main/dashboard/kopasgat/kopasgat_distribution.dart';
import 'package:panen_uang_app/screens/main/dashboard/last-activity/last_activity.dart';
import 'package:panen_uang_app/screens/main/dashboard/latest-purchase/latest_purchase.dart';
import 'package:panen_uang_app/screens/main/dashboard/latest-sales/latest_sales.dart';
import 'package:panen_uang_app/screens/main/dashboard/ledger/close_ledger.dart';
import 'package:panen_uang_app/screens/main/dashboard/pasgat/pasgat_distribution.dart';
import 'package:panen_uang_app/screens/main/dashboard/purchase/purchase.dart';
import 'package:panen_uang_app/screens/main/dashboard/sales/sales.dart';
import 'package:panen_uang_app/screens/main/dashboard/trending-item/trending_item.dart';
import 'package:provider/provider.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final role = userProvider.user?.role ?? '-';

    List<Widget> dashboardSections = [
      const TrendingItem(),
      const SizedBox(height: 8),
      const Sales(),
      const SizedBox(height: 8),
      const Purchase(),
      const SizedBox(height: 8),
      const LatestSalesSection(),
      const SizedBox(height: 8),
      if (role == 'Kopasgat' || role == 'Pusat') const LatestPurchaseSection(),
      const SizedBox(height: 8),
      const LastActivitySection(),
      const SizedBox(height: 8),
      if (role == 'Kopasgat' || role == 'Pusat')
        const KopasgatDistributionSection(),
      const SizedBox(height: 8),
      if (role == 'Pasgat' || role == 'Pusat')
        const PasgatDistributionSection(),
      const SizedBox(height: 8),
      if (role == 'Kopasgat' || role == 'Pusat') const CloseLedgerSection(),
    ];

    return Scaffold(
      body: Container(
        color: const Color(0xFFEBEBEB),
        child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(children: dashboardSections)),
      ),
    );
  }
}

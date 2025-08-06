import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:panen_uang_app/helpers/auth/auth_check.dart';
import 'package:panen_uang_app/models/dashboard/close_ledger.dart';
import 'package:panen_uang_app/models/dashboard/kopasgat_distribution.dart';
import 'package:panen_uang_app/models/dashboard/last_activity.dart';
import 'package:panen_uang_app/models/dashboard/latest_purchase.dart';
import 'package:panen_uang_app/models/dashboard/latest_sales.dart';
import 'package:panen_uang_app/models/dashboard/pasgat_distribution.dart';
import 'package:panen_uang_app/models/dashboard/purchase.dart';
import 'package:panen_uang_app/models/dashboard/sales.dart';
import 'package:panen_uang_app/models/dashboard/trending_item.dart';
import 'package:panen_uang_app/models/distribusi-kopasgat/kopasgat_distribution_provider.dart';
import 'package:panen_uang_app/models/distribusi-pasgat/distribusi_pasgat_provider.dart';
import 'package:panen_uang_app/models/master-data/area.dart';
import 'package:panen_uang_app/models/master-data/area_category.dart';
import 'package:panen_uang_app/models/master-data/bank.dart';
import 'package:panen_uang_app/models/master-data/bank_category.dart';
import 'package:panen_uang_app/models/master-data/courier.dart';
import 'package:panen_uang_app/models/master-data/danjen.dart';
import 'package:panen_uang_app/models/master-data/dankopasgat.dart';
import 'package:panen_uang_app/models/master-data/dankopasgat_category.dart';
import 'package:panen_uang_app/models/master-data/kopasgat.dart';
import 'package:panen_uang_app/models/master-data/kopasgat_category.dart';
import 'package:panen_uang_app/models/master-data/metode_bayar.dart';
import 'package:panen_uang_app/models/master-data/panglima.dart';
import 'package:panen_uang_app/models/master-data/pasgat.dart';
import 'package:panen_uang_app/models/master-data/wadanjen.dart';
import 'package:panen_uang_app/models/pembelian/purchase_invoice_provider.dart';
import 'package:panen_uang_app/models/pembelian/purchase_order_provider.dart';
import 'package:panen_uang_app/models/pembelian/purchase_payment_provider.dart';
import 'package:panen_uang_app/models/pembelian/receive_item_provider.dart';
import 'package:panen_uang_app/models/pembelian/supplier.dart';
import 'package:panen_uang_app/models/penjualan/panen_uang.dart';
import 'package:panen_uang_app/models/penjualan/penjualan.dart';
import 'package:panen_uang_app/models/penjualan/permintaan_tutup_buku.dart';
import 'package:panen_uang_app/models/penjualan/terima_penjualan.dart';
import 'package:panen_uang_app/models/penjualan/tutup_buku.dart';
import 'package:panen_uang_app/models/persediaan/category.dart';
import 'package:panen_uang_app/models/persediaan/item_provider.dart';
import 'package:panen_uang_app/models/persediaan/item_transfer_provider.dart';
import 'package:panen_uang_app/models/persediaan/receive_item_transfer_provider.dart';
import 'package:panen_uang_app/models/persediaan/supply_adjustment_provider.dart';
import 'package:panen_uang_app/models/persediaan/unit.dart';
import 'package:panen_uang_app/models/persediaan/user_category.dart';
import 'package:panen_uang_app/models/persediaan/warehouse.dart';
import 'package:panen_uang_app/providers/user_provider.dart';
import 'package:panen_uang_app/screens/distribusi-kopasgat/delivery-item/delivery_item_kopasgat.dart';
import 'package:panen_uang_app/screens/distribusi-kopasgat/receive-item/receive_item_kopasgat.dart';
import 'package:panen_uang_app/screens/distribusi-kopasgat/request-item/request_item_kopasgat.dart';
import 'package:panen_uang_app/screens/distribusi-kopasgat/return-item/return_item_kopasgat.dart';
import 'package:panen_uang_app/screens/distribusi-pasgat/pengiriman_barang/pengiriman_barang_pasgat.dart';
import 'package:panen_uang_app/screens/distribusi-pasgat/permintaan_barang/permintaan_barang_pasgat.dart';
import 'package:panen_uang_app/screens/distribusi-pasgat/retur_barang/retur_barang_pasgat.dart';
import 'package:panen_uang_app/screens/distribusi-pasgat/terima_barang/terima_barang_pasgat.dart';
import 'package:panen_uang_app/screens/main/home.dart';
import 'package:panen_uang_app/screens/main/profile/eula.dart';
import 'package:panen_uang_app/screens/main/profile/privacy_policy.dart';
import 'package:panen_uang_app/screens/main/profile/terms_conditions.dart';
import 'package:panen_uang_app/screens/master-data/area.dart';
import 'package:panen_uang_app/screens/master-data/bank.dart';
import 'package:panen_uang_app/screens/master-data/courier.dart';
import 'package:panen_uang_app/screens/master-data/danjen.dart';
import 'package:panen_uang_app/screens/master-data/dankopasgat.dart';
import 'package:panen_uang_app/screens/master-data/kopasgat.dart';
import 'package:panen_uang_app/screens/master-data/numbering.dart';
import 'package:panen_uang_app/screens/master-data/panglima.dart';
import 'package:panen_uang_app/screens/master-data/pasgat.dart';
import 'package:panen_uang_app/screens/master-data/wadanjen.dart';
import 'package:panen_uang_app/screens/pembelian/purchase-invoice/purchase_invoice.dart';
import 'package:panen_uang_app/screens/pembelian/purchase-order/purchase_order.dart';
import 'package:panen_uang_app/screens/pembelian/purchase-payment/purchase_payment.dart';
import 'package:panen_uang_app/screens/pembelian/receive-item/receive_item.dart';
import 'package:panen_uang_app/screens/pembelian/supplier.dart';
import 'package:panen_uang_app/screens/pembelian/supplier_category.dart';
import 'package:panen_uang_app/screens/penjualan/panen_uang/panen_uang.dart';
import 'package:panen_uang_app/screens/penjualan/penjualan/penjualan.dart';
import 'package:panen_uang_app/screens/penjualan/permintaan_tutup_buku/permintaan_tutup_buku.dart';
import 'package:panen_uang_app/screens/penjualan/terima_penjualan/terima_penjualan.dart';
import 'package:panen_uang_app/screens/penjualan/tutup_buku/tutup_buku.dart';
import 'package:panen_uang_app/screens/persediaan/category.dart';
import 'package:panen_uang_app/screens/persediaan/item-transfer/item_transfer.dart';
import 'package:panen_uang_app/screens/persediaan/item/item.dart';
import 'package:panen_uang_app/screens/persediaan/receive-item-transfer/receive_item_transfer.dart';
import 'package:panen_uang_app/screens/persediaan/supply-adjustment/supply_adjustment.dart';
import 'package:panen_uang_app/screens/persediaan/unit.dart';
import 'package:panen_uang_app/screens/persediaan/warehouse.dart';

import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  await dotenv.load(fileName: ".env");
  runApp(MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => UserProvider()),
      ChangeNotifierProvider(create: (context) => AreaService()),
      ChangeNotifierProvider(create: (context) => AreaCategoryService()),
      ChangeNotifierProvider(create: (context) => CourierService()),
      ChangeNotifierProvider(create: (context) => BankService()),
      ChangeNotifierProvider(create: (context) => BankCategoryService()),
      ChangeNotifierProvider(create: (context) => PanglimaService()),
      ChangeNotifierProvider(create: (context) => DanjenService()),
      ChangeNotifierProvider(create: (context) => WadanjenService()),
      ChangeNotifierProvider(create: (context) => PasgatService()),
      ChangeNotifierProvider(create: (context) => KopasgatService()),
      ChangeNotifierProvider(create: (context) => KopasgatCategoryService()),
      ChangeNotifierProvider(create: (context) => DankopasgatService()),
      ChangeNotifierProvider(create: (context) => DankopasgatCategoryService()),
      ChangeNotifierProvider(create: (context) => SupplierService()),
      ChangeNotifierProvider(create: (context) => UnitService()),
      ChangeNotifierProvider(create: (context) => CategoryService()),
      ChangeNotifierProvider(create: (context) => WarehouseService()),
      ChangeNotifierProvider(create: (context) => UserCategoryService()),
      ChangeNotifierProvider(create: (context) => DistribusiPasgatProvider()),
      ChangeNotifierProvider(
          create: (context) => KopasgatDistributionProvider()),
      ChangeNotifierProvider(create: (context) => MetodeBayarService()),
      ChangeNotifierProvider(create: (context) => PenjualanService()),
      ChangeNotifierProvider(create: (context) => TerimaPenjualanService()),
      ChangeNotifierProvider(create: (context) => PermintaanTutupBukuService()),
      ChangeNotifierProvider(create: (context) => TutupBukuService()),
      ChangeNotifierProvider(create: (context) => PanenUangService()),
      ChangeNotifierProvider(
          create: (context) => SupplyAdjustmentProviderService()),
      ChangeNotifierProvider(
          create: (context) => ItemTransferProviderService()),
      ChangeNotifierProvider(
          create: (context) => ReceiveItemTransferProviderService()),
      ChangeNotifierProvider(
          create: (context) => PurchaseOrderProviderService()),
      ChangeNotifierProvider(create: (context) => ReceiveItemProviderService()),
      ChangeNotifierProvider(
          create: (context) => PurchaseInvoiceProviderService()),
      ChangeNotifierProvider(
          create: (context) => PurchasePaymentProviderService()),
      ChangeNotifierProvider(create: (context) => ItemProviderService()),
      ChangeNotifierProvider(create: (_) => TrendingItemService()),
      ChangeNotifierProvider(create: (_) => SalesService()),
      ChangeNotifierProvider(create: (_) => PurchaseService()),
      ChangeNotifierProvider(create: (_) => LatestPurchaseService()),
      ChangeNotifierProvider(create: (_) => LatestSalesService()),
      ChangeNotifierProvider(create: (_) => LastActivityService()),
      ChangeNotifierProvider(create: (_) => KopasgatDistributionService()),
      ChangeNotifierProvider(create: (_) => PasgatDistributionService()),
      ChangeNotifierProvider(create: (_) => CloseLedgerService()),
    ],
    child: const MyApp(),
  ));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Pharmacy App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          titleTextStyle: TextStyle(
            color: Colors.black,
            fontSize: 18,
          ),
        ),
        drawerTheme: const DrawerThemeData(
          backgroundColor: Colors.white,
        ),
        bottomSheetTheme: const BottomSheetThemeData(
          backgroundColor: Colors.white,
        ),
        scaffoldBackgroundColor: Colors.white,
        cardTheme: const CardThemeData(
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(
              Radius.circular(8),
            ),
            // side: BorderSide(
            //   color: Color.fromRGBO(206, 212, 218, 0.5),
            //   width: 0.5,
            // ),
          ),
          margin: EdgeInsets.all(0),
          elevation: 0,
        ),
      ),
      locale: const Locale('id', 'ID'),
      supportedLocales: const [
        Locale('en', 'US'),
        Locale('id', 'ID'), // Indonesian locale
      ],
      // Add localization delegates for the Indonesian language
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      initialRoute: '/',
      routes: {
        '/': (context) => const AuthCheck(),
        '/dashboard': (context) => const HomeScreen(),
        '/wilayah': (context) => const AreaScreen(),
        '/panglima': (context) => const PanglimaScreen(),
        '/danjen': (context) => const DanjenScreen(),
        '/wadanjen': (context) => const WadanjenScreen(),
        '/dankopasgat': (context) => const DankopasgatScreen(),
        '/kopasgat': (context) => const KopasgatScreen(),
        '/kurir': (context) => const CourierScreen(),
        '/pasgat': (context) => const PasgatScreen(),
        '/numbering': (context) => const NumberingScreen(),
        '/bank': (context) => const BankScreen(),
        '/satuan': (context) => const UnitScreen(),
        '/gudang': (context) => const WarehouseScreen(),
        '/kategori-barang': (context) => const CategoryScreen(),
        '/barang': (context) => const ItemScreen(),
        '/penyesuaian-persediaan': (context) => const SupplyAdjustmentScreen(),
        '/pemindahan-barang': (context) => const ItemTransferScreen(),
        '/terima-pemindahan-barang': (context) =>
            const ReceiveItemTransferScreen(),
        '/kategori-pemasok': (context) => const SupplierCategoryScreen(),
        '/pemasok': (context) => const SupplierScreen(),
        '/pesanan-pembelian': (context) => const PurchaseOrderScreen(),
        '/terima-pembelian': (context) => const ReceiveItemScreen(),
        '/faktur-pembelian': (context) => const PurchaseInvoiceScreen(),
        '/pembayaran-pembelian': (context) => const PurchasePaymentScreen(),
        '/permintaan-barang-kopasgat': (context) =>
            const RequestItemKopasgatScreen(),
        '/pengiriman-barang-kopasgat': (context) =>
            const DeliveryItemKopasgatScreen(),
        '/terima-barang-kopasgat': (context) =>
            const ReceiveItemKopasgatScreen(),
        '/retur-barang-kopasgat': (context) => const ReturnItemKopasgatScreen(),
        '/permintaan-barang-pasgat': (context) =>
            const PermintaanBarangPasgatScreen(),
        '/pengiriman-barang-pasgat': (context) =>
            const PengirimanBarangPasgatScreen(),
        '/terima-barang-pasgat': (context) => const TerimaBarangPasgatScreen(),
        '/retur-barang-pasgat': (context) => const ReturBarangPasgatScreen(),
        '/penjualan': (context) => const PenjualanScreen(),
        '/terima-penjualan': (context) => const TerimaPenjualanScreen(),
        '/permintaan-tutup-buku': (context) =>
            const PermintaanTutupBukuScreen(),
        '/tutup-buku': (context) => const TutupBukuScreen(),
        '/panen-uang': (context) => const PanenUangScreen(),
        '/eula': (context) => const Eula(),
        '/privacy-policy': (context) => const PrivacyPolicy(),
        '/terms-conditions': (context) => const TermsConditions(),
      },
    );
  }
}

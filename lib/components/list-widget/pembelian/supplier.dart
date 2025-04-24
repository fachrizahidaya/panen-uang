import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/card/custom_card.dart';
import 'package:panen_uang_app/components/custom_description.dart';
import 'package:panen_uang_app/models/pembelian/supplier.dart';
import 'package:provider/provider.dart';

class SupplierListWidget extends StatefulWidget {
  final String apiUrl;
  final Function(Supplier? currentSupplier) onSupplierTap;
  final String searchQuery;
  final int? categoryId;
  final bool? canUpdate;

  const SupplierListWidget(
      {super.key,
      required this.apiUrl,
      required this.onSupplierTap,
      required this.searchQuery,
      this.categoryId,
      this.canUpdate});

  @override
  State<SupplierListWidget> createState() => _SupplierListWidgetState();
}

class _SupplierListWidgetState extends State<SupplierListWidget> {
  late SupplierService _supplierService;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _supplierService = SupplierService();
    _supplierService.fetchSuppliers(isInitialLoad: true);

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent &&
          !_supplierService.isLoading &&
          _supplierService.hasMoreData) {
        _supplierService.fetchSuppliers();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(SupplierListWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.searchQuery != widget.searchQuery ||
        oldWidget.categoryId != widget.categoryId) {
      _supplierService.fetchSuppliers(
          isInitialLoad: true, searchQuery: widget.searchQuery);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<SupplierService>(
      create: (_) => _supplierService,
      child: Consumer<SupplierService>(
        builder: (context, supplierService, _) {
          if (supplierService.isLoading && supplierService.suppliers.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (supplierService.suppliers.isEmpty) {
            return const Center(
              child: CustomDescription(text: 'No Data'),
            );
          }

          return RefreshIndicator(
              onRefresh: supplierService.refetchSuppliers,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                // child: ConstrainedBox(
                //   constraints: BoxConstraints(
                //       minHeight: MediaQuery.of(context).size.height),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(8),
                      controller: _scrollController,
                      itemCount: supplierService.suppliers.length +
                          (supplierService.hasMoreData ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index < supplierService.suppliers.length) {
                          final supplier = supplierService.suppliers[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: GestureDetector(
                              onTap: () => widget.onSupplierTap(supplier),
                              child: CustomCard(
                                  canUpdate: widget.canUpdate,
                                  child: ListTile(
                                    title: Text(supplier.name ?? '-'),
                                    subtitle: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(supplier.category ?? '-'),
                                      ],
                                    ),
                                  )),
                            ),
                          );
                        } else {
                          return const Center(
                            child: Padding(
                              padding: EdgeInsets.all(16.0),
                              child: CircularProgressIndicator(),
                            ),
                          );
                        }
                      },
                    ),
                  ],
                ),
                // ),
              ));
        },
      ),
    );
  }
}

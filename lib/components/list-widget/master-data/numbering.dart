import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/card/custom_card.dart';
import 'package:panen_uang_app/components/custom_description.dart';
import 'package:panen_uang_app/models/master-data/numbering.dart';
import 'package:provider/provider.dart';

class NumberingListWidget extends StatefulWidget {
  final String apiUrl;
  final Function(Numbering? currentNumbering) onNumberingTap;
  final String searchQuery;
  final bool? canUpdate;

  const NumberingListWidget({
    super.key,
    required this.apiUrl,
    required this.onNumberingTap,
    required this.searchQuery,
    this.canUpdate,
  });

  @override
  State<NumberingListWidget> createState() => _NumberingListWidgetState();
}

class _NumberingListWidgetState extends State<NumberingListWidget> {
  late NumberingService _numberingService;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _numberingService = NumberingService();
    _numberingService.fetchNumbering(isInitialLoad: true);

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent &&
          !_numberingService.isLoading &&
          _numberingService.hasMoreData) {
        // Trigger lazy loading when reaching near the bottom of the list
        _numberingService.fetchNumbering();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(NumberingListWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.searchQuery != widget.searchQuery) {
      _numberingService.fetchNumbering(
          isInitialLoad: true, searchQuery: widget.searchQuery);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<NumberingService>(
      create: (_) => _numberingService,
      child: Consumer<NumberingService>(
        builder: (context, numberingService, _) {
          if (numberingService.isLoading &&
              numberingService.numbering.isEmpty) {
            // Show loading indicator while initially loading data
            return const Center(child: CircularProgressIndicator());
          }

          if (numberingService.numbering.isEmpty) {
            return const Center(
              child: CustomDescription(text: 'No Data'),
            );
          }

          return RefreshIndicator(
              onRefresh: numberingService.refetchNumbering, // Pull-to-refresh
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
                      itemCount: numberingService.numbering.length +
                          (numberingService.hasMoreData
                              ? 1
                              : 0), // +1 for lazy load
                      itemBuilder: (context, index) {
                        if (index < numberingService.numbering.length) {
                          // Render area item
                          final numbering = numberingService.numbering[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: GestureDetector(
                              onTap: () => widget.onNumberingTap(numbering),
                              child: CustomCard(
                                  canUpdate: widget.canUpdate,
                                  child: ListTile(
                                    title: Text(numbering.name ?? '-'),
                                  )),
                            ),
                          );
                        } else {
                          // Trigger lazy loading when reaching the end
                          return const SizedBox.shrink();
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

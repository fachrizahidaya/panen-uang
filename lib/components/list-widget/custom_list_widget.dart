import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/card/custom_card.dart';
import 'package:panen_uang_app/components/custom_description.dart';

class CustomListWidget<T> extends StatefulWidget {
  final Future<List<T>> Function({bool isInitialLoad, String? searchQuery})?
      fetchItems;
  final List<T>? initialItems;
  final Function(T? currentItem) onItemTap;
  final Widget Function(T item) itemBuilder;
  final String? searchQuery;

  const CustomListWidget({
    super.key,
    this.fetchItems,
    this.initialItems,
    required this.onItemTap,
    required this.itemBuilder,
    this.searchQuery,
  });

  @override
  State<CustomListWidget<T>> createState() => _CustomListWidgetState<T>();
}

class _CustomListWidgetState<T> extends State<CustomListWidget<T>> {
  late List<T> _items;
  bool _isLoading = false;
  bool _hasMoreData = true;

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _items = widget.initialItems ?? [];
    if (widget.fetchItems != null) {
      _fetchItems(isInitialLoad: true);
    }

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent &&
          !_isLoading &&
          _hasMoreData &&
          widget.fetchItems != null) {
        _fetchItems();
      }
    });
  }

  @override
  void didUpdateWidget(CustomListWidget<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.searchQuery != widget.searchQuery) {
      _fetchItems(isInitialLoad: true, searchQuery: widget.searchQuery);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _fetchItems(
      {bool isInitialLoad = false, String? searchQuery}) async {
    if (isInitialLoad) {
      setState(() {
        _items.clear();
        _hasMoreData = true;
      });
    }

    if (_isLoading || !_hasMoreData) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final newItems = await widget.fetchItems!(
        isInitialLoad: isInitialLoad,
        searchQuery: searchQuery ?? widget.searchQuery,
      );

      setState(() {
        _items.addAll(newItems);
        _hasMoreData = newItems.isNotEmpty;
      });
    } catch (e) {
      setState(() {
        _hasMoreData = false;
      });
      throw Exception("Error fetching items: $e");
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading && _items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_items.isEmpty) {
      return const Center(
        child: CustomDescription(text: 'No Data'),
      );
    }

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      controller: _scrollController,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.all(8),
            itemCount: _items.length + (_hasMoreData ? 1 : 0),
            itemBuilder: (context, index) {
              if (index < _items.length) {
                final item = _items[index];

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: GestureDetector(
                      onTap: () => widget.onItemTap(item),
                      child: CustomCard(
                        child: widget.itemBuilder(item),
                      )),
                );
              } else {
                return const SizedBox.shrink();
              }
            },
          ),
        ],
      ),
    );
  }
}

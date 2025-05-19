import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:panen_uang_app/components/button/custom_floating_action_button.dart';
import 'package:panen_uang_app/components/card/custom_card.dart';
import 'package:panen_uang_app/components/custom_description.dart';
import 'package:panen_uang_app/components/form/form_select.dart';
import 'package:panen_uang_app/components/form/select_dialog.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/models/persediaan/category.dart';
import 'package:panen_uang_app/models/persediaan/item_provider.dart';
import 'package:panen_uang_app/screens/persediaan/item/detail/item_detail.dart';
import 'package:panen_uang_app/screens/persediaan/item/form/create_item.dart';
import 'package:provider/provider.dart';

class ItemListWidget extends StatefulWidget {
  final String apiUrl;
  final int? categoryId;
  final bool? canUpdate;
  final bool canCreate;

  const ItemListWidget(
      {super.key,
      required this.apiUrl,
      this.categoryId,
      this.canUpdate,
      required this.canCreate});

  @override
  State<ItemListWidget> createState() => _ItemListWidgetState();
}

class _ItemListWidgetState extends State<ItemListWidget> {
  final ScrollController _scrollController = ScrollController();

  bool _isFiltered = false;
  bool avaiableCreate = false;
  bool _firstLoading = true;
  final List<dynamic> _dataList = [];

  bool _isLoadMore = true;
  bool _hasMore = true;
  String _search = '';
  int page = 0;

  Map<String, String> params = {'search': '', 'page': '0'};

  _openFilter() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(16),
        ),
      ),
      enableDrag: true,
      isDismissible: true,
      isScrollControlled: true,
      builder: (BuildContext context) {
        return FormFilter(
          params: params,
          onHandleFilter: _handleFilter,
          onSubmitFilter: _submitFilter,
        );
      },
    );
  }

  Future<void> _handleSearch(String value) async {
    setState(() {
      params = {'search': value.toString(), 'page': '0'};
    });

    _loadMore();
  }

  Future<void> _handleFilter(key, value) async {
    setState(() {
      params['page'] = '0';
      if (value.toString() != '') {
        params[key.toString()] = value.toString();
      } else {
        params.remove(key.toString());
      }
    });

    if (params['kategori_barang_id'] == null) {
      setState(() {
        _isFiltered = false;
      });
    } else {
      setState(() {
        _isFiltered = true;
      });
    }

    _loadMore();
  }

  Future<void> _submitFilter() async {
    Navigator.pop(context);
    _loadMore();
  }

  Future<void> _loadMore() async {
    _isLoadMore = true;

    if (params['page'] == '0') {
      setState(() {
        _dataList.clear();
        _firstLoading = true;
        _hasMore = true;
      });
    }

    String newPage = (int.parse(params['page']!) + 1).toString();
    setState(() {
      params['page'] = newPage;
    });

    await Provider.of<ItemProviderService>(context, listen: false)
        .getDataList(params);

    // ignore: use_build_context_synchronously
    List<dynamic> loadData =
        // ignore: use_build_context_synchronously
        Provider.of<ItemProviderService>(context, listen: false).dataList;

    if (loadData.isEmpty) {
      setState(() {
        _firstLoading = false;
        _isLoadMore = false;
        _hasMore = false;
      });
    } else {
      setState(() {
        _dataList.addAll(loadData);
        _firstLoading = false;
        _isLoadMore = false;
      });
    }
  }

  _refetch() {
    Future.delayed(Duration.zero, () {
      setState(() {
        params = {'search': _search, 'page': '0'};
      });
      _loadMore();
    });
  }

  @override
  void initState() {
    super.initState();
    setState(() {
      params = {'search': _search, 'page': '0'};
    });
    Future.delayed(Duration.zero, () {
      _loadMore();
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Container(
              color: const Color(0xFFEBEBEB),
              padding: const EdgeInsets.all(8),
              child: Stack(
                alignment: Alignment.centerRight,
                children: [
                  TextField(
                    decoration: InputDecoration(
                        hintText: 'Search',
                        prefixIcon: const Icon(Icons.search),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: Colors.grey.shade200,
                          ),
                        ),
                        filled: true,
                        fillColor: Colors.white),
                    onChanged: (value) => setState(() {
                      _search = value;
                    }),
                    onSubmitted: (value) => _handleSearch(value),
                  ),
                  Positioned(
                    right: 8,
                    child: InkWell(
                      onTap: () {
                        _openFilter();
                      },
                      child: Stack(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            child: const Icon(
                              Icons.filter_list,
                              color: Colors.black,
                            ),
                          ),
                          Positioned(
                            top: 0,
                            right: 0,
                            child: _isFiltered
                                ? Container(
                                    height: 10,
                                    width: 10,
                                    decoration: const BoxDecoration(
                                      borderRadius: BorderRadius.all(
                                        Radius.circular(5),
                                      ),
                                      color: Colors.red,
                                    ),
                                  )
                                : Container(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              )),
          Expanded(
              child: Container(
            color: const Color(0xFFEBEBEB),
            child: _firstLoading
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : _dataList.isEmpty
                    ? const Center(
                        child: CustomDescription(text: 'No Data'),
                      )
                    : RefreshIndicator(
                        onRefresh: () {
                          return Future.delayed(Duration.zero, () {
                            _loadMore();
                          });
                        },
                        child: ListView.separated(
                          shrinkWrap: true,
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.all(8),
                          controller: _scrollController,
                          itemCount: _hasMore
                              ? _dataList.length + 1
                              : _dataList.length,
                          itemBuilder: (context, index) {
                            if (index >= _dataList.length) {
                              if (!_isLoadMore) {
                                Future.delayed(Duration.zero, () {
                                  _loadMore();
                                });
                              }

                              return const SizedBox.shrink();
                            }
                            return GestureDetector(
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ItemDetailScreen(
                                    itemId: _dataList[index]['id'].toString(),
                                  ),
                                ),
                              ).then(
                                  (value) => value == true ? _refetch() : null),
                              child: CustomCard(
                                child: Padding(
                                  padding: const EdgeInsets.all(12.0),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      ClipRRect(
                                        borderRadius:
                                            BorderRadius.circular(8.0),
                                        child:
                                            _dataList[index]['gambar'] != null
                                                ? Image.network(
                                                    '${dotenv.env['API_IMAGE']}${_dataList[index]['gambar'].toString()}', // Use the 'gambar' property
                                                    height:
                                                        50, // Adjust height as needed
                                                    width:
                                                        50, // Set fixed width for the image
                                                    fit: BoxFit
                                                        .cover, // Cover the available space
                                                    errorBuilder: (context,
                                                            error,
                                                            stackTrace) =>
                                                        const Icon(
                                                      Icons
                                                          .broken_image, // Fallback icon if the image fails to load
                                                      size: 50,
                                                      color: Colors.grey,
                                                    ),
                                                  )
                                                : Container(
                                                    height:
                                                        50, // Match the placeholder size to the image size
                                                    width: 50,
                                                    color: Colors.grey[
                                                        300], // Placeholder background color
                                                    child: const Icon(
                                                      Icons
                                                          .image, // Placeholder icon for missing image
                                                      size: 30,
                                                      color: Colors.grey,
                                                    ),
                                                  ),
                                      ),
                                      const SizedBox(width: 12.0),
                                      Expanded(
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.start,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              _dataList[index]['nama']
                                                  .toString(),
                                              style: const TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            const SizedBox(height: 4.0),
                                            Text(
                                              _dataList[index]['sku']
                                                  .toString(),
                                              style: const TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            const SizedBox(height: 4.0),
                                            Text(
                                              _dataList[index]
                                                          ['kategori_barang']
                                                      ['nama']
                                                  .toString(),
                                              style: const TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                          separatorBuilder: (BuildContext context, int index) {
                            return CustomTheme().vGap('xl');
                          },
                        ),
                      ),
          )),
        ],
      ),
      floatingActionButton: Visibility(
        visible: widget.canCreate && !_firstLoading,
        child: CustomFloatingActionButton(
          onPressed: () => Navigator.of(context)
              .push(
                MaterialPageRoute(
                  builder: (context) => const CreateItemScreen(),
                ),
              )
              .then((value) => _refetch()),
          icon: const Icon(
            Icons.add,
            color: Colors.white,
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}

class FormFilter extends StatefulWidget {
  // ignore: prefer_typing_uninitialized_variables
  final params;
  // ignore: prefer_typing_uninitialized_variables
  final onHandleFilter;
  // ignore: prefer_typing_uninitialized_variables
  final onSubmitFilter;
  const FormFilter(
      {super.key, this.params, this.onHandleFilter, this.onSubmitFilter});

  @override
  State<FormFilter> createState() => _FormFilterState();
}

class _FormFilterState extends State<FormFilter> {
  List<dynamic> categoryOption = [];

  Future<void> _getPasgat() async {
    await Provider.of<CategoryService>(context, listen: false)
        .fetchCategories();
    final result =
        // ignore: use_build_context_synchronously
        Provider.of<CategoryService>(context, listen: false).categories;

    setState(() {
      categoryOption = result;
    });
  }

  _selectCategory() {
    showModalBottomSheet(
      context: context,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(16),
        ),
      ),
      backgroundColor: Colors.white,
      isScrollControlled: true,
      builder: (BuildContext context) {
        return SelectDialog(
            label: 'Kategori',
            options: categoryOption,
            selected: widget.params['id'].toString(),
            handleChangeValue: (e) {
              setState(() {
                widget.onHandleFilter('id', e['value']);
                widget.onHandleFilter('nama', e['label'].toString());
              });
            });
      },
    );
  }

  @override
  void initState() {
    super.initState();

    _getPasgat();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: CustomTheme().containerBottomSheetDecoration(),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomTheme().horizontalLineBottomSheet(),
          Padding(
            padding: const EdgeInsets.only(
              left: 16.0,
              right: 16,
              bottom: 16,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Filter',
                    style: TextStyle(
                      fontSize: CustomTheme().fontSize('xl'),
                      fontWeight: CustomTheme().fontWeight('bold'),
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    widget.onSubmitFilter();
                  },
                  child: Text(
                    'Submit',
                    style: TextStyle(
                      color: CustomTheme().colors('base'),
                      fontSize: CustomTheme().fontSize('md'),
                      fontWeight: CustomTheme().fontWeight('bold'),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
            child: Column(
              children: [
                Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FormSelect(
                      label: 'Kategori',
                      onTap: () => _selectCategory(),
                      selectedLabel: widget.params['nama'] ?? '',
                      selectedValue: widget.params['id'] ?? '',
                      required: false,
                    ),
                    CustomTheme().vGap('xl'),
                  ],
                )
              ],
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:panen_uang_app/components/badge.dart';
import 'package:panen_uang_app/components/button/custom_floating_action_button.dart';
import 'package:panen_uang_app/components/custom_description.dart';
import 'package:panen_uang_app/components/form/form_dropdown.dart';
import 'package:panen_uang_app/components/form/form_group.dart';
import 'package:panen_uang_app/components/form/form_select.dart';
import 'package:panen_uang_app/components/form/select_dialog.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/helpers/helper.dart';
import 'package:panen_uang_app/models/pembelian/purchase_invoice_provider.dart';
import 'package:panen_uang_app/models/pembelian/supplier.dart';
import 'package:panen_uang_app/providers/user_provider.dart';
import 'package:panen_uang_app/screens/pembelian/purchase-invoice/detail/purchase_invoice_detail.dart';
import 'package:panen_uang_app/screens/pembelian/purchase-invoice/form/create_purchase_invoice.dart';
import 'package:provider/provider.dart';

class PurchaseInvoiceListWidget extends StatefulWidget {
  final String apiUrl;
  final int? supplierId;
  final String? status;
  final DateTime? beginDate;
  final DateTime? endDate;
  final DateTime? beginDueDate;
  final DateTime? endDueDate;
  final bool? canUpdate;
  final bool canCreate;

  const PurchaseInvoiceListWidget(
      {super.key,
      required this.apiUrl,
      this.supplierId,
      this.status,
      this.beginDate,
      this.endDate,
      this.beginDueDate,
      this.endDueDate,
      this.canUpdate,
      required this.canCreate});

  @override
  State<PurchaseInvoiceListWidget> createState() =>
      _PurchaseInvoiceListWidgetState();
}

class _PurchaseInvoiceListWidgetState extends State<PurchaseInvoiceListWidget> {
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

    if (params['dari_tanggal'] == null &&
        params['sampai_tanggal'] == null &&
        params['dari_jatuh_tempo'] == null &&
        params['sampai_jatuh_tempo'] == null &&
        params['pemasok_id'] == null &&
        params['status'] == null) {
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

    await Provider.of<PurchaseInvoiceProviderService>(context, listen: false)
        .getDataList(params);

    // ignore: use_build_context_synchronously
    List<dynamic> loadData =
        // ignore: use_build_context_synchronously
        Provider.of<PurchaseInvoiceProviderService>(context, listen: false)
            .dataList;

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
                                  builder: (context) =>
                                      PurchaseInvoiceDetailScreen(
                                    purchaseInvoiceId:
                                        _dataList[index]['id'].toString(),
                                  ),
                                ),
                              ).then((value) => value == true
                                  ? _refetch()
                                  : null), // widget.onPenjualanTap(penjualan)
                              child: Card(
                                  child: Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          _dataList[index]['nomor'].toString(),
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        CustomBadge(
                                          label: _dataList[index]['status']
                                              .toString(),
                                          size: 'xs',
                                          bgColor: CustomTheme().statusColor(
                                            _dataList[index]['status']
                                                .toString(),
                                          ),
                                          textColor:
                                              CustomTheme().statusTextColor(
                                            _dataList[index]['status']
                                                .toString(),
                                          ),
                                        ),
                                      ],
                                    ),
                                    Text(
                                      Helper().dateConvert(
                                        DateTime.parse(
                                          _dataList[index]['tanggal']
                                              .toString(),
                                        ),
                                      ),
                                    ),
                                    Text("Jatuh Tempo: ${Helper().dateConvert(
                                      DateTime.parse(
                                        _dataList[index]['jatuh_tempo']
                                            .toString(),
                                      ),
                                    )}"),
                                    Text(
                                      _dataList[index]['pemasok']['nama']
                                          .toString(),
                                    ),
                                    const SizedBox(
                                      height: 4,
                                    ),
                                    const SizedBox(
                                      height: 4,
                                    ),
                                    Container(
                                      alignment: Alignment.centerRight,
                                      child: Text(
                                        Helper().currencyFormat(
                                            _dataList[index]['total']),
                                        style: const TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              )),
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
                  builder: (context) => const CreatePurchaseInvoiceScreen(),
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
  TextEditingController dariTanggalInput = TextEditingController();
  TextEditingController sampaiTanggalInput = TextEditingController();
  TextEditingController dariJatuhTempoInput = TextEditingController();
  TextEditingController sampaiJatuhTempoInput = TextEditingController();

  int? pemasokId;
  String? namaPemasok = '';

  List<dynamic> supplierOption = [];
  List<dynamic> statusOption = [
    {'label': 'Semua', 'value': ''},
    {'label': 'Belum Dibayar', 'value': 'Belum Dibayar'},
    {'label': 'Lunas', 'value': 'Lunas'},
    {'label': 'Dibayar Sebagian', 'value': 'Dibayar Sebagian'},
  ];

  Future<void> _getSupplier() async {
    final authUser = Provider.of<UserProvider>(context, listen: false).user;
    if (authUser?.role == 'Pusat') {
      await Provider.of<SupplierService>(context, listen: false).fetchOption();
      final result =
          // ignore: use_build_context_synchronously
          Provider.of<SupplierService>(context, listen: false).listOption;

      setState(() {
        supplierOption = result;
      });
    }
  }

  _selectSupplier() {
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
            label: 'Pemasok',
            options: supplierOption,
            selected: pemasokId.toString(),
            handleChangeValue: (e) {
              setState(() {
                pemasokId = e['value'];
                namaPemasok = e['label'].toString();
              });
            });
      },
    );
  }

  @override
  void initState() {
    super.initState();
    _getSupplier();
  }

  @override
  Widget build(BuildContext context) {
    setState(() {
      dariTanggalInput.text = widget.params['dari_tanggal'] ?? '';
      sampaiTanggalInput.text = widget.params['sampai_tanggal'] ?? '';
      dariTanggalInput.text = widget.params['dari_jatuh_tempo'] ?? '';
      sampaiTanggalInput.text = widget.params['sampai_jatuh_tempo'] ?? '';
    });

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
                    // widget.onHandleFilter();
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
                      label: 'Pemasok',
                      onTap: () => _selectSupplier(),
                      selectedLabel: namaPemasok.toString(),
                      selectedValue: pemasokId.toString(),
                      required: false,
                    ),
                    CustomTheme().vGap('xl'),
                  ],
                ),
                Row(
                  children: [
                    Expanded(
                      child: FormGroup(
                        label: 'Dari Tanggal',
                        formControl: TextFormField(
                          controller: dariTanggalInput,
                          style: const TextStyle(
                            fontSize: 16,
                          ),
                          decoration: CustomTheme().inputDateDecoration(
                              clearable:
                                  dariTanggalInput.text != '' ? true : false,
                              onPressClear: () => {
                                    setState(() {
                                      widget.onHandleFilter('dari_tanggal', '');
                                      dariTanggalInput.text = '';
                                    })
                                  }),
                          keyboardType: TextInputType.datetime,
                          readOnly:
                              true, //set it true, so that user will not able to edit text
                          onTap: () async {
                            DateTime? pickedDate = await showDatePicker(
                              context: context,
                              initialDate: DateTime.now(),
                              firstDate: DateTime(2020),
                              lastDate: DateTime(2101),
                              builder: (context, child) {
                                return Theme(
                                  data: ThemeData.light().copyWith(
                                    colorScheme: ColorScheme.light(
                                      primary: CustomTheme()
                                          .colors('base'), // <-- SEE HERE
                                      onPrimary: Colors.white, // <-- SEE HERE
                                      onSurface: Colors.black87, // <-- SEE HERE
                                    ),
                                  ),
                                  child: child!,
                                );
                              },
                            );

                            if (pickedDate != null) {
                              String formattedDate =
                                  DateFormat('yyyy-MM-dd').format(pickedDate);
                              setState(() {
                                dariTanggalInput.text = formattedDate;
                                widget.onHandleFilter(
                                    'dari_tanggal', formattedDate);
                                // _formData['deadline'] = formattedDate;
                              });
                            }
                          },
                        ),
                      ),
                    ),
                    CustomTheme().hGap('md'),
                    Expanded(
                      child: FormGroup(
                        label: 'Sampai Tanggal',
                        formControl: TextFormField(
                          controller: sampaiTanggalInput,
                          style: const TextStyle(
                            fontSize: 16,
                          ),
                          decoration: CustomTheme().inputDateDecoration(
                              clearable:
                                  sampaiTanggalInput.text != '' ? true : false,
                              onPressClear: () => {
                                    setState(() {
                                      widget.onHandleFilter(
                                          'sampai_tanggal', '');
                                      sampaiTanggalInput.text = '';
                                    })
                                  }),
                          keyboardType: TextInputType.datetime,
                          readOnly:
                              true, //set it true, so that user will not able to edit text
                          onTap: () async {
                            DateTime? pickedDate = await showDatePicker(
                              context: context,
                              initialDate: DateTime.now(),
                              firstDate: DateTime(2020),
                              lastDate: DateTime(2101),
                              builder: (context, child) {
                                return Theme(
                                  data: ThemeData.light().copyWith(
                                    colorScheme: ColorScheme.light(
                                      primary: CustomTheme()
                                          .colors('base'), // <-- SEE HERE
                                      onPrimary: Colors.white, // <-- SEE HERE
                                      onSurface: Colors.black87, // <-- SEE HERE
                                    ),
                                  ),
                                  child: child!,
                                );
                              },
                            );

                            if (pickedDate != null) {
                              String formattedDate =
                                  DateFormat('yyyy-MM-dd').format(pickedDate);
                              setState(() {
                                sampaiTanggalInput.text = formattedDate;
                                widget.onHandleFilter(
                                    'sampai_tanggal', formattedDate);
                                // _formData['deadline'] = formattedDate;
                              });
                            }
                          },
                        ),
                      ),
                    ),
                  ],
                ),
                CustomTheme().vGap('xl'),
                Row(
                  children: [
                    Expanded(
                      child: FormGroup(
                        label: 'Dari Jatuh Tempo',
                        formControl: TextFormField(
                          controller: dariJatuhTempoInput,
                          style: const TextStyle(
                            fontSize: 16,
                          ),
                          decoration: CustomTheme().inputDateDecoration(
                              clearable:
                                  dariTanggalInput.text != '' ? true : false,
                              onPressClear: () => {
                                    setState(() {
                                      widget.onHandleFilter(
                                          'dari_jatuh_tempo', '');
                                      dariTanggalInput.text = '';
                                    })
                                  }),
                          keyboardType: TextInputType.datetime,
                          readOnly:
                              true, //set it true, so that user will not able to edit text
                          onTap: () async {
                            DateTime? pickedDate = await showDatePicker(
                              context: context,
                              initialDate: DateTime.now(),
                              firstDate: DateTime(2020),
                              lastDate: DateTime(2101),
                              builder: (context, child) {
                                return Theme(
                                  data: ThemeData.light().copyWith(
                                    colorScheme: ColorScheme.light(
                                      primary: CustomTheme()
                                          .colors('base'), // <-- SEE HERE
                                      onPrimary: Colors.white, // <-- SEE HERE
                                      onSurface: Colors.black87, // <-- SEE HERE
                                    ),
                                  ),
                                  child: child!,
                                );
                              },
                            );

                            if (pickedDate != null) {
                              String formattedDate =
                                  DateFormat('yyyy-MM-dd').format(pickedDate);
                              setState(() {
                                dariTanggalInput.text = formattedDate;
                                widget.onHandleFilter(
                                    'dari_jatuh_tempo', formattedDate);
                                // _formData['deadline'] = formattedDate;
                              });
                            }
                          },
                        ),
                      ),
                    ),
                    CustomTheme().hGap('md'),
                    Expanded(
                      child: FormGroup(
                        label: 'Sampai Jatuh Tempo',
                        formControl: TextFormField(
                          controller: sampaiJatuhTempoInput,
                          style: const TextStyle(
                            fontSize: 16,
                          ),
                          decoration: CustomTheme().inputDateDecoration(
                              clearable:
                                  sampaiTanggalInput.text != '' ? true : false,
                              onPressClear: () => {
                                    setState(() {
                                      widget.onHandleFilter(
                                          'sampai_jatuh_tempo', '');
                                      sampaiTanggalInput.text = '';
                                    })
                                  }),
                          keyboardType: TextInputType.datetime,
                          readOnly:
                              true, //set it true, so that user will not able to edit text
                          onTap: () async {
                            DateTime? pickedDate = await showDatePicker(
                              context: context,
                              initialDate: DateTime.now(),
                              firstDate: DateTime(2020),
                              lastDate: DateTime(2101),
                              builder: (context, child) {
                                return Theme(
                                  data: ThemeData.light().copyWith(
                                    colorScheme: ColorScheme.light(
                                      primary: CustomTheme()
                                          .colors('base'), // <-- SEE HERE
                                      onPrimary: Colors.white, // <-- SEE HERE
                                      onSurface: Colors.black87, // <-- SEE HERE
                                    ),
                                  ),
                                  child: child!,
                                );
                              },
                            );

                            if (pickedDate != null) {
                              String formattedDate =
                                  DateFormat('yyyy-MM-dd').format(pickedDate);
                              setState(() {
                                sampaiTanggalInput.text = formattedDate;
                                widget.onHandleFilter(
                                    'sampai_tanggal', formattedDate);
                                // _formData['deadline'] = formattedDate;
                              });
                            }
                          },
                        ),
                      ),
                    ),
                  ],
                ),
                CustomTheme().vGap('xl'),
                FormDropdown(
                  label: 'Status',
                  options: statusOption,
                  onChange: (value) {
                    setState(() {
                      widget.onHandleFilter('status', value);
                    });
                  },
                  selectedValue: widget.params['status'],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

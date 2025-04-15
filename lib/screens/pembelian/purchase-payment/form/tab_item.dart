import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/form/form_dropdown.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/helpers/helper.dart';
import 'package:panen_uang_app/models/pembelian/purchase_invoice_provider.dart';
import 'package:panen_uang_app/screens/pembelian/purchase-payment/form/form_item.dart';
import 'package:provider/provider.dart';

class TabItem extends StatefulWidget {
  final List<dynamic> arrItem;
  // ignore: prefer_typing_uninitialized_variables
  final formData;
  // ignore: prefer_typing_uninitialized_variables
  final onHandleChangeInput;

  const TabItem(
      {super.key,
      required this.arrItem,
      required this.formData,
      this.onHandleChangeInput});

  @override
  State<TabItem> createState() => _TabItemState();
}

class _TabItemState extends State<TabItem> {
  late List<dynamic> data = [];
  late List<dynamic> arrFaktur = [];
  late List<dynamic> fakturOnprogressOption = [];
  late List<dynamic> listFakturPending = [];
  late Map fakturSelected = {};
  late List<dynamic> arrSelected = [];

  List<dynamic> get filteredFakturOptions {
    return fakturOnprogressOption
        .where((item) => !arrSelected.contains(item['value'].toString()))
        .toList();
  }

  Future<void> _getFakturOnprogressOption(pemasokId) async {
    await Provider.of<PurchaseInvoiceProviderService>(context, listen: false)
        .getDataListOption('/pending', {'pemasok_id': pemasokId.toString()});
    final result =
        // ignore: use_build_context_synchronously
        Provider.of<PurchaseInvoiceProviderService>(context, listen: false)
            .dataListOption;
    setState(() {
      if (result.isNotEmpty) {
        fakturOnprogressOption = result[0];
      } else {
        fakturOnprogressOption = [];
      }
    });
  }

  Future<void> _addFakturSelected(dynamic requestId) async {
    final id = int.tryParse(requestId);
    if (id != null && !arrSelected.contains(id)) {
      setState(() {
        arrSelected.add(id);
      });
    }
  }

  Future<void> _getFakturSelected(fakturId) async {
    await Provider.of<PurchaseInvoiceProviderService>(context, listen: false)
        .getDataView(fakturId);
    final result =
        // ignore: use_build_context_synchronously
        Provider.of<PurchaseInvoiceProviderService>(context, listen: false)
            .dataView;
    setState(() {
      if (result.isNotEmpty) {
        fakturSelected = result[0];
        listFakturPending.add({
          'nomor': fakturSelected['nomor'],
          'faktur_pembelian_id': fakturSelected['id'],
          'id': fakturSelected['id'],
          'jumlah_terutang': fakturSelected['terutang'],
          'jumlah_pembayaran': fakturSelected['dibayar'],
          'diskon': fakturSelected['diskon'],
          'total_pembayaran': fakturSelected['total'],
          'tanggal': fakturSelected['tanggal'],
          'is_checked': true,
        });
        widget.onHandleChangeInput('faktur', listFakturPending);

        widget.onHandleChangeInput(
            'jumlah_pembayaran', fakturSelected['terutang']);
        widget.onHandleChangeInput(
            'faktur_dibayar', fakturSelected['terutang']);
        widget.onHandleChangeInput('diskon', fakturSelected['diskon']);
      } else {
        fakturSelected = [] as Map;
        listFakturPending.add({
          'nomor': fakturSelected['nomor'],
          'faktur_pembelian_id': fakturSelected['id'],
          'id': fakturSelected['id'],
          'jumlah_terutang': fakturSelected['terutang'],
          'jumlah_pembayaran': fakturSelected['dibayar'],
          'diskon': fakturSelected['diskon'],
          'total_pembayaran': fakturSelected['total'],
          'tanggal': fakturSelected['tanggal'],
          'is_checked': true,
        });
        widget.onHandleChangeInput('faktur', listFakturPending);

        widget.onHandleChangeInput(
            'jumlah_pembayaran', fakturSelected['terutang']);
        widget.onHandleChangeInput(
            'faktur_dibayar', fakturSelected['terutang']);
        widget.onHandleChangeInput('diskon', fakturSelected['diskon']);
      }
    });
  }

  Future<void> _getFakturPending(fakturId) async {
    try {
      setState(() {
        for (var item in fakturOnprogressOption) {
          if (arrFaktur.isNotEmpty) {
            var exist = arrFaktur.firstWhere(
              (open) => open['faktur_pembelian_id'] == item['id'],
            );

            if (exist == null) {
              listFakturPending.add({
                'nomor': item['nomor'],
                'faktur_pembelian_id': item['id'],
                'id': item['id'],
                'jumlah_terutang': item['terutang'],
                'jumlah_pembayaran': item['dibayar'],
                'diskon': item['diskon'],
                'total_pembayaran': item['total'],
                'tanggal': item['tanggal'],
                'is_checked': true,
              });
            }
            widget.onHandleChangeInput('faktur', listFakturPending);
            widget.onHandleChangeInput('jumlah_pembayaran', item['terutang']);
            widget.onHandleChangeInput('faktur_dibayar', item['terutang']);
            widget.onHandleChangeInput('diskon', item['diskon']);
          } else {
            listFakturPending.add({
              'nomor': item['nomor'],
              'faktur_pembelian_id': item['id'],
              'id': item['id'],
              'jumlah_terutang': item['terutang'],
              'jumlah_pembayaran': item['dibayar'],
              'diskon': item['diskon'],
              'total_pembayaran': item['total'],
              'tanggal': item['tanggal'],
              'is_checked': true,
            });
            widget.onHandleChangeInput('faktur', listFakturPending);
            widget.onHandleChangeInput('jumlah_pembayaran', item['terutang']);
            widget.onHandleChangeInput('faktur_dibayar', item['terutang']);
            widget.onHandleChangeInput('diskon', item['diskon']);
          }
        }
      });
    } catch (e) {
      throw Exception("Error fetching faktur option: $e");
    }
  }

  _editBarang(index) {
    final editBarang = widget.arrItem[index];

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(16),
        ),
      ),
      enableDrag: true,
      isDismissible: false,
      isScrollControlled: true,
      builder: (BuildContext context) {
        return FormItem(formData: widget.formData, editBarang: editBarang);
      },
    ).then((value) => value != null
        ? setState(() {
            widget.arrItem[index] = value;
          })
        : null);
  }

  _addItem() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(16),
        ),
      ),
      enableDrag: true,
      isDismissible: false,
      isScrollControlled: true,
      builder: (BuildContext context) {
        return const FormItem();
      },
    ).then((value) => value != null
        ? setState(() {
            widget.arrItem.add(value);
          })
        : null);
  }

  @override
  void initState() {
    super.initState();

    _getFakturOnprogressOption(widget.formData['pemasok_id']);
  }

  @override
  Widget build(BuildContext context) {
    final List<dynamic> data = widget.formData['faktur'];

    return Scaffold(
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: CustomTheme().padding('md'),
            child: FormDropdown(
              label: 'Faktur',
              options: filteredFakturOptions,
              onChange: (value) {
                _getFakturSelected(value);
              },
              selectedValue: null,
              req: true,
            ),
          ),
          Expanded(
            child: data.isNotEmpty
                ? ListView.separated(
                    scrollDirection: Axis.vertical,
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount: data.length,
                    shrinkWrap: true,
                    padding: const EdgeInsets.all(16),
                    itemBuilder: (context, index) {
                      return GestureDetector(
                        // onTap: () => _editBarang(index),
                        child: Card(
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                data[index]['no_referensi'] != null
                                    ? Text(
                                        data[index]['no_referensi'].toString(),
                                        style: TextStyle(
                                          fontSize:
                                              CustomTheme().fontSize('lg'),
                                          fontWeight: CustomTheme()
                                              .fontWeight('semibold'),
                                        ),
                                      )
                                    : SizedBox(),
                                Text(
                                  data[index]['nomor'].toString(),
                                  style: TextStyle(
                                    fontSize: CustomTheme().fontSize('lg'),
                                    fontWeight:
                                        CustomTheme().fontWeight('semibold'),
                                  ),
                                ),
                                CustomTheme().vGap('md'),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      'Jumlah Bayar',
                                    ),
                                    Text(
                                      Helper().currencyFormat(data[index]
                                              ['jumlah_pembayaran'] ??
                                          0),
                                      style: TextStyle(
                                        fontSize: CustomTheme().fontSize('lg'),
                                        fontWeight: CustomTheme()
                                            .fontWeight('semibold'),
                                      ),
                                    ),
                                  ],
                                ),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      'Total Bayar',
                                    ),
                                    Text(
                                      Helper().currencyFormat(
                                          data[index]['total_pembayaran'] ?? 0),
                                      style: TextStyle(
                                        fontSize: CustomTheme().fontSize('lg'),
                                        fontWeight: CustomTheme()
                                            .fontWeight('semibold'),
                                      ),
                                    ),
                                  ],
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
                  )
                : const Center(
                    child: Text('No Data'),
                  ),
          ),
        ],
      ),
    );
  }
}

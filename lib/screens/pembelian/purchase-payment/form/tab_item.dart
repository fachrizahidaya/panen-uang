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
  final Function hitungTotal;

  // ignore: prefer_typing_uninitialized_variables
  final onHandleChangeInput;

  const TabItem(
      {super.key,
      required this.arrItem,
      required this.formData,
      this.onHandleChangeInput,
      required this.hitungTotal});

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
    final id = int.tryParse(fakturId.toString());

    if (id != null && arrSelected.contains(id)) {
      return;
    }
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
          'jumlah_terutang': fakturSelected['total'],
          'jumlah_pembayaran': fakturSelected['total'],
          'diskon': fakturSelected['diskon'],
          'total_pembayaran': fakturSelected['total'],
          'tanggal': fakturSelected['tanggal'],
          'is_checked': true,
        });
        widget.onHandleChangeInput('faktur', listFakturPending);

        widget.onHandleChangeInput(
            'jumlah_pembayaran', fakturSelected['total']);
        widget.onHandleChangeInput('faktur_dibayar', fakturSelected['total']);
        widget.onHandleChangeInput('diskon', fakturSelected['diskon']);
      } else {
        fakturSelected = {};
        listFakturPending.add({
          'nomor': fakturSelected['nomor'],
          'faktur_pembelian_id': fakturSelected['id'],
          'id': fakturSelected['id'],
          'jumlah_terutang': fakturSelected['total'],
          'jumlah_pembayaran': fakturSelected['total'],
          'diskon': fakturSelected['diskon'],
          'total_pembayaran': fakturSelected['total'],
          'tanggal': fakturSelected['tanggal'],
          'is_checked': true,
        });
        widget.onHandleChangeInput('faktur', listFakturPending);

        widget.onHandleChangeInput(
            'jumlah_pembayaran', fakturSelected['total']);
        widget.onHandleChangeInput('faktur_dibayar', fakturSelected['total']);
        widget.onHandleChangeInput('diskon', fakturSelected['diskon']);
      }
    });
    _addFakturSelected(fakturId);
  }

  // Future<void> _getFakturPending(fakturId) async {
  //   try {
  //     setState(() {
  //       for (var item in fakturOnprogressOption) {
  //         if (arrFaktur.isNotEmpty) {
  //           var exist = arrFaktur.firstWhere(
  //             (open) => open['faktur_pembelian_id'] == item['id'],
  //           );

  //           if (exist == null) {
  //             listFakturPending.add({
  //               'nomor': item['nomor'],
  //               'faktur_pembelian_id': item['id'],
  //               'id': item['id'],
  //               'jumlah_terutang': item['terutang'],
  //               'jumlah_pembayaran': item['dibayar'],
  //               'diskon': item['diskon'],
  //               'total_pembayaran': item['total'],
  //               'tanggal': item['tanggal'],
  //               'is_checked': true,
  //             });
  //           }
  //           widget.onHandleChangeInput('faktur', listFakturPending);
  //           widget.onHandleChangeInput('jumlah_pembayaran', item['terutang']);
  //           widget.onHandleChangeInput('faktur_dibayar', item['terutang']);
  //           widget.onHandleChangeInput('diskon', item['diskon']);
  //         } else {
  //           listFakturPending.add({
  //             'nomor': item['nomor'],
  //             'faktur_pembelian_id': item['id'],
  //             'id': item['id'],
  //             'jumlah_terutang': item['terutang'],
  //             'jumlah_pembayaran': item['dibayar'],
  //             'diskon': item['diskon'],
  //             'total_pembayaran': item['total'],
  //             'tanggal': item['tanggal'],
  //             'is_checked': true,
  //           });
  //           widget.onHandleChangeInput('faktur', listFakturPending);
  //           widget.onHandleChangeInput('jumlah_pembayaran', item['terutang']);
  //           widget.onHandleChangeInput('faktur_dibayar', item['terutang']);
  //           widget.onHandleChangeInput('diskon', item['diskon']);
  //         }
  //       }
  //     });
  //   } catch (e) {
  //     throw Exception("Error fetching faktur option: $e");
  //   }
  // }

  _editBarang(index) {
    final editBarang = widget.formData['faktur'][index];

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
        return FormItem(
          formData: widget.formData,
          editBarang: editBarang,
          onHandleChangeInput: widget.onHandleChangeInput,
          hitungTotal: widget.hitungTotal,
        );
      },
    ).then((value) => value != null
        ? setState(() {
            widget.arrItem[index] = value;
            widget.hitungTotal();
          })
        : null);
  }

  // _addItem() {
  //   showModalBottomSheet(
  //     context: context,
  //     shape: const RoundedRectangleBorder(
  //       borderRadius: BorderRadius.vertical(
  //         top: Radius.circular(16),
  //       ),
  //     ),
  //     enableDrag: true,
  //     isDismissible: false,
  //     isScrollControlled: true,
  //     builder: (BuildContext context) {
  //       return const FormItem();
  //     },
  //   ).then((value) => value != null
  //       ? setState(() {
  //           widget.arrItem.add(value);
  //         })
  //       : null);
  // }

  void _deleteItem(int index) {
    final deleteItem = widget.formData['faktur'][index];
    final referensiId = deleteItem['faktur_pembelian_id'];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Item'),
        content: const Text('Apakah Anda yakin ingin menghapus item ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                widget.formData['faktur'].removeAt(index);

                // Remove referensi_id from arrSelected if it exists
                if (referensiId != null && arrSelected.contains(referensiId)) {
                  arrSelected.remove(referensiId);
                }
              });

              Navigator.pop(context);
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    widget.hitungTotal();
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
      backgroundColor: const Color(0xFFEBEBEB),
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
                        onTap: () => _editBarang(index),
                        child: Card(
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                GestureDetector(
                                  onTap: () => _editBarang(index),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      data[index]['nomor'] != null
                                          ? Text(
                                              data[index]['nomor'].toString(),
                                              style: TextStyle(
                                                fontSize: CustomTheme()
                                                    .fontSize('lg'),
                                                fontWeight: CustomTheme()
                                                    .fontWeight('semibold'),
                                              ),
                                            )
                                          : SizedBox(),
                                      Text(
                                        data[index]['nomor'].toString(),
                                        style: TextStyle(
                                          fontSize:
                                              CustomTheme().fontSize('lg'),
                                          fontWeight: CustomTheme()
                                              .fontWeight('semibold'),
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
                                                    ['total_pembayaran'] ??
                                                0),
                                            style: TextStyle(
                                              fontSize:
                                                  CustomTheme().fontSize('lg'),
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
                                            Helper().currencyFormat(data[index]
                                                    ['total_pembayaran'] ??
                                                0),
                                            style: TextStyle(
                                              fontSize:
                                                  CustomTheme().fontSize('lg'),
                                              fontWeight: CustomTheme()
                                                  .fontWeight('semibold'),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 16),
                                      // Bottom delete button
                                      Align(
                                        alignment: Alignment.centerRight,
                                        child: ElevatedButton.icon(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.red,
                                            foregroundColor: Colors.white,
                                          ),
                                          onPressed: () => _deleteItem(index),
                                          icon: const Icon(
                                            Icons.delete,
                                            color: Colors.white,
                                          ),
                                          label: const Text("Hapus"),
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

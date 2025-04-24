import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/button/custom_floating_action_button.dart';
import 'package:panen_uang_app/components/card/custom_card.dart';
import 'package:panen_uang_app/components/custom_description.dart';
import 'package:panen_uang_app/components/form/dynamic_form_screen.dart';
import 'package:panen_uang_app/helpers/show_delete_confirmation.dart';
import 'package:panen_uang_app/helpers/show_result_dialog.dart';
import 'package:panen_uang_app/models/master-data/bank_category.dart';
import 'package:panen_uang_app/models/master-data/dankopasgat_category.dart';
import 'package:panen_uang_app/models/master-data/kopasgat.dart';
import 'package:provider/provider.dart';

class KopasgatListWidget extends StatefulWidget {
  final String apiUrl;
  final String searchQuery;
  final int? dankopasgatId;
  final bool? canUpdate;
  final bool? canCreate;

  const KopasgatListWidget(
      {super.key,
      required this.apiUrl,
      required this.searchQuery,
      this.dankopasgatId,
      this.canUpdate,
      this.canCreate});

  @override
  State<KopasgatListWidget> createState() => _KopasgatListWidgetState();
}

class _KopasgatListWidgetState extends State<KopasgatListWidget> {
  late KopasgatService _kopasgatService;
  final ScrollController _scrollController = ScrollController();
  final DankopasgatCategoryService _dankopasgatCategoryService =
      DankopasgatCategoryService();
  final BankCategoryService _bankCategoryService = BankCategoryService();

  List<DankopasgatCategory> dankopasgatCategories = [];
  List<BankCategory> bankCategories = [];

  @override
  void initState() {
    super.initState();
    _kopasgatService = KopasgatService();
    _kopasgatService.fetchKopasgats(isInitialLoad: true);
    _fetchDankopasgatCategories();
    _fetchBankCategories();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent - 100 &&
          !_kopasgatService.isLoading &&
          _kopasgatService.hasMoreData) {
        _kopasgatService.fetchKopasgats();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(KopasgatListWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.searchQuery != widget.searchQuery ||
        oldWidget.dankopasgatId != widget.dankopasgatId) {
      _kopasgatService.fetchKopasgats(
          isInitialLoad: true,
          searchQuery: widget.searchQuery,
          dankopasgatId: widget.dankopasgatId);
    }
  }

  Future<void> _fetchDankopasgatCategories() async {
    try {
      await _dankopasgatCategoryService.fetchDankopasgatCategories(
          isInitialLoad: true);
      setState(() {
        dankopasgatCategories =
            _dankopasgatCategoryService.dankopasgatCategories;
      });
    } catch (e) {
      throw Exception("Error fetching categories: $e");
    }
  }

  Future<void> _fetchBankCategories() async {
    try {
      await _bankCategoryService.fetchBankCategories(isInitialLoad: true);
      setState(() {
        bankCategories = _bankCategoryService.bankCategories;
      });
    } catch (e) {
      throw Exception("Error fetching categories: $e");
    }
  }

  void _navigateToForm(Kopasgat? currentKopasgat) {
    final TextEditingController nameController =
        TextEditingController(text: currentKopasgat?.name ?? '');
    final TextEditingController addressontroller =
        TextEditingController(text: currentKopasgat?.address ?? '');
    final TextEditingController phoneController = TextEditingController(
        text: currentKopasgat?.phoneNumber != null
            ? currentKopasgat!.phoneNumber.toString()
            : '');
    final TextEditingController accountNameController =
        TextEditingController(text: currentKopasgat?.accountName ?? '');
    final TextEditingController accountController = TextEditingController(
        text: currentKopasgat?.accountNumber != null
            ? currentKopasgat!.accountNumber.toString()
            : '');

    DankopasgatCategory? selectedDan = currentKopasgat != null
        ? dankopasgatCategories.firstWhere(
            (dankopasgat) => dankopasgat.label == currentKopasgat.dankopasgat,
            orElse: () => dankopasgatCategories.first,
          )
        : null;

    BankCategory? selectedBank = currentKopasgat != null
        ? bankCategories.firstWhere(
            (bank) => bank.label == currentKopasgat.bank,
            orElse: () => bankCategories.first,
          )
        : null;

    final fields = [
      FormFieldData(
          label: 'Nama KoPasgat',
          controller: nameController,
          hint: '',
          fieldType: FieldType.text,
          isRequired: true),
      FormFieldData(
          label: 'DanKoPasgat',
          controller: TextEditingController(text: selectedDan?.label ?? ''),
          hint: 'Pilih DanKoPasgat',
          options: dankopasgatCategories
              .map((dankopasgat) => dankopasgat.label)
              .where((name) => name != null)
              .cast<String>()
              .toList(),
          fieldType: FieldType.dropdown,
          isRequired: true,
          selectedValue: selectedDan?.label,
          selectedId: selectedDan?.value),
      FormFieldData(
          label: 'Alamat',
          controller: addressontroller,
          hint: '',
          fieldType: FieldType.textArea,
          isRequired: false),
      FormFieldData(
          label: 'No. Whatsapp',
          controller: phoneController,
          hint: '',
          fieldType: FieldType.text,
          isRequired: false),
      FormFieldData(
          label: 'Bank',
          controller: TextEditingController(text: selectedBank?.label ?? ''),
          hint: 'Pilih bank',
          options: bankCategories
              .map((bank) => bank.label)
              .where((name) => name != null)
              .cast<String>()
              .toList(),
          fieldType: FieldType.dropdown,
          isRequired: false,
          selectedValue: selectedBank?.label),
      FormFieldData(
          label: 'Nama Rekening',
          controller: accountNameController,
          hint: '',
          fieldType: FieldType.text,
          isRequired: false),
      FormFieldData(
          label: 'No. Rekening',
          controller: accountController,
          hint: '',
          fieldType: FieldType.text,
          isRequired: false),
    ];

    final isSubmitting = ValueNotifier<bool>(false);

    Navigator.push(
        context,
        MaterialPageRoute(
            builder: (context) => DynamicFormScreen(
                  fields: fields,
                  title: currentKopasgat != null
                      ? 'Edit KoPasgat'
                      : 'Tambah KoPasgat',
                  submitLabel: currentKopasgat != null ? 'Save' : 'Submit',
                  isLoading: isSubmitting.value,
                  isAllowed: widget.canUpdate!,
                  onSubmit: () async {
                    if (isSubmitting.value) return;

                    bool isValid = fields.every(
                        (field) => field.controller.text.trim().isNotEmpty);

                    if (isValid) {
                      final int? selectedBankId = bankCategories
                          .firstWhere((bank) =>
                              bank.label ==
                              fields
                                  .firstWhere((field) => field.label == 'Bank')
                                  .selectedValue)
                          .value;
                      final bank = fields
                              .firstWhere((field) => field.label == 'Bank')
                              .selectedValue ??
                          '';
                      final int? selectedDankopasgatId = dankopasgatCategories
                          .firstWhere((dankopasgat) =>
                              dankopasgat.label ==
                              fields
                                  .firstWhere(
                                      (field) => field.label == 'DanKoPasgat')
                                  .selectedValue)
                          .value;
                      final dan = fields
                              .firstWhere(
                                  (field) => field.label == 'DanKoPasgat')
                              .selectedValue ??
                          '';
                      final kopasgatName = nameController.text.trim();
                      final kopasgatDan = dan;
                      final kopasgatAddress = addressontroller.text.trim();
                      final kopasgatPhoneNumber = phoneController.text.trim();
                      final kopasgatBank = bank;
                      final kopasgatAccount = accountController.text.trim();
                      final kopasgatAccountName =
                          accountNameController.text.trim();

                      final newKopasgat = Kopasgat(
                          name: kopasgatName,
                          address: kopasgatAddress,
                          dankopasgat: kopasgatDan,
                          dankopasgatId: selectedDankopasgatId,
                          phoneNumber: int.parse(kopasgatPhoneNumber),
                          accountName: kopasgatAccountName,
                          bank: kopasgatBank,
                          bankId: selectedBankId,
                          accountNumber: int.parse(kopasgatAccount));
                      try {
                        isSubmitting.value = true;
                        String? responseMessage;

                        if (currentKopasgat != null) {
                          await _kopasgatService.updateKopasgat(
                              currentKopasgat.id, newKopasgat, isSubmitting);
                        } else {
                          await _kopasgatService.addKopasgat(
                              newKopasgat, isSubmitting);
                        }
                        if (context.mounted) {
                          Navigator.pop(context);
                          showResultDialog(
                              context: context,
                              success: true,
                              actionType:
                                  currentKopasgat != null ? 'edit' : 'add',
                              customMessage: responseMessage);
                        }
                      } catch (error) {
                        if (context.mounted) {
                          showResultDialog(
                              context: context,
                              success: false,
                              actionType:
                                  currentKopasgat != null ? 'edit' : 'add',
                              customMessage: error.toString());
                        }
                      } finally {
                        isSubmitting.value = false;
                      }
                    } else {
                      showResultDialog(
                        context: context,
                        success: false,
                        actionType: currentKopasgat != null ? 'edit' : 'add',
                      );
                    }
                  },
                  onDelete: currentKopasgat != null
                      ? () => showDeleteConfirmationDialog(
                            title: 'Delete',
                            message: 'Anda yakin ingin menghapus data ini?',
                            context: context,
                            isLoading: isSubmitting.value,
                            onConfirm: () async {
                              if (isSubmitting.value) return;
                              try {
                                isSubmitting.value = true;
                                String? responseMessage;

                                await _kopasgatService.deleteKopasgat(
                                    currentKopasgat.id, isSubmitting);
                                if (context.mounted) {
                                  Navigator.pop(context);
                                  Navigator.pop(context);
                                  showResultDialog(
                                      context: context,
                                      success: true,
                                      actionType: 'delete',
                                      customMessage: responseMessage);
                                }
                              } catch (error) {
                                if (context.mounted) {
                                  showResultDialog(
                                      context: context,
                                      success: false,
                                      actionType: 'delete',
                                      customMessage: error.toString());
                                }
                              } finally {
                                isSubmitting.value = false;
                              }
                            },
                          )
                      : null,
                )));
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ChangeNotifierProvider<KopasgatService>(
          create: (_) => _kopasgatService,
          child: Consumer<KopasgatService>(
            builder: (context, kopasgatService, _) {
              if (kopasgatService.isLoading &&
                  kopasgatService.kopasgats.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }
              if (kopasgatService.kopasgats.isEmpty) {
                return const Center(
                  child: CustomDescription(text: 'No Data'),
                );
              }

              return RefreshIndicator(
                  onRefresh: kopasgatService.refetchKopasgats,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(8),
                    controller: _scrollController,
                    itemCount: kopasgatService.kopasgats.length +
                        (kopasgatService.hasMoreData ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index < kopasgatService.kopasgats.length) {
                        final kopasgat = kopasgatService.kopasgats[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: GestureDetector(
                            onTap: () => _navigateToForm(kopasgat),
                            child: CustomCard(
                                canUpdate: widget.canUpdate,
                                child: ListTile(
                                  title: Text(kopasgat.name ?? '-'),
                                  subtitle: Text(kopasgat.dankopasgat ?? '-'),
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
                  ));
            },
          ),
        ),
        if (widget.canCreate!)
          Positioned(
              bottom: 16,
              right: 16,
              child: CustomFloatingActionButton(
                onPressed: () => _navigateToForm(null),
                icon: const Icon(
                  Icons.add,
                  color: Colors.white,
                ),
              ))
      ],
    );
  }
}

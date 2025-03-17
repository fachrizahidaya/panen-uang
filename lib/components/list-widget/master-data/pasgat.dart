import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:panen_uang_app/components/button/custom_floating_action_button.dart';
import 'package:panen_uang_app/components/card/custom_card.dart';
import 'package:panen_uang_app/components/custom_description.dart';
import 'package:panen_uang_app/components/form/dynamic_form_screen.dart';
import 'package:panen_uang_app/helpers/show_delete_confirmation.dart';
import 'package:panen_uang_app/helpers/show_result_dialog.dart';
import 'package:panen_uang_app/models/master-data/bank.dart';
import 'package:panen_uang_app/models/master-data/bank_category.dart';
import 'package:panen_uang_app/models/master-data/kopasgat.dart';
import 'package:panen_uang_app/models/master-data/kopasgat_category.dart';
import 'package:panen_uang_app/models/master-data/pasgat.dart';
import 'package:provider/provider.dart';

class PasgatListWidget extends StatefulWidget {
  final String apiUrl;
  final String searchQuery;
  final int? kopasgatId;
  final bool? canUpdate;
  final bool? canCreate;

  const PasgatListWidget(
      {super.key,
      required this.apiUrl,
      required this.searchQuery,
      this.kopasgatId,
      this.canUpdate,
      this.canCreate});

  @override
  State<PasgatListWidget> createState() => _PasgatListWidgetState();
}

class _PasgatListWidgetState extends State<PasgatListWidget> {
  late PasgatService _pasgatService;
  final ScrollController _scrollController = ScrollController();
  final KopasgatService _kopasgatService = KopasgatService();
  final BankService _bankService = BankService();
  final KopasgatCategoryService _kopasgatCategoryService =
      KopasgatCategoryService();
  final BankCategoryService _bankCategoryService = BankCategoryService();

  List<KopasgatCategory> kopasgatCategories = [];
  List<BankCategory> bankCategories = [];
  List<Kopasgat> kopasgats = [];
  List<Bank> banks = [];

  @override
  void initState() {
    super.initState();
    _pasgatService = PasgatService();
    _pasgatService.fetchPasgats(isInitialLoad: true);
    _fetchKopasgats();
    _fetchBanks();
    _fetchKopasgatCategories();
    _fetchBankCategories();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent - 100 &&
          !_pasgatService.isLoading &&
          _pasgatService.hasMoreData) {
        _pasgatService.fetchPasgats();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(PasgatListWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.searchQuery != widget.searchQuery ||
        oldWidget.kopasgatId != widget.kopasgatId) {
      _pasgatService.fetchPasgats(
          isInitialLoad: true,
          searchQuery: widget.searchQuery,
          kopasgatId: widget.kopasgatId);
    }
  }

  Future<void> _fetchKopasgats() async {
    try {
      await _kopasgatService.fetchKopasgats(isInitialLoad: true);
      setState(() {
        kopasgats = _kopasgatService.kopasgats;
      });
    } catch (e) {
      throw Exception("Error fetching kopasgats: $e");
    }
  }

  Future<void> _fetchBanks() async {
    try {
      await _bankService.fetchBanks(isInitialLoad: true);
      setState(() {
        banks = _bankService.banks;
      });
    } catch (e) {
      throw Exception("Error fetching banks: $e");
    }
  }

  Future<void> _fetchKopasgatCategories() async {
    try {
      await _kopasgatCategoryService.fetchKopasgatCategories(
          isInitialLoad: true);
      setState(() {
        kopasgatCategories = _kopasgatCategoryService.kopasgatCategories;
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

  void _navigateToForm(Pasgat? currentPasgat) {
    final TextEditingController nameController =
        TextEditingController(text: currentPasgat?.name ?? '');
    final TextEditingController addressontroller =
        TextEditingController(text: currentPasgat?.address ?? '');
    final TextEditingController phoneController = TextEditingController(
        text: currentPasgat?.phoneNumber != null
            ? currentPasgat!.phoneNumber.toString()
            : '');
    final TextEditingController accountNameController =
        TextEditingController(text: currentPasgat?.accountName ?? '');
    final TextEditingController outletNameController =
        TextEditingController(text: currentPasgat?.outlet ?? '');
    final TextEditingController accountController = TextEditingController(
        text: currentPasgat?.accountNumber != null
            ? currentPasgat!.accountNumber.toString()
            : '');
    final TextEditingController dateController = TextEditingController(
      text: currentPasgat?.dateJoined != null
          ? DateFormat('dd-MM-yyyy').format(currentPasgat!.dateJoined!)
          : '',
    );
    KopasgatCategory? selectedKo = currentPasgat != null
        ? kopasgatCategories.firstWhere(
            (kopasgat) => kopasgat.label == currentPasgat.kopasgat,
            orElse: () => kopasgatCategories.first,
          )
        : null;

    BankCategory? selectedBank = currentPasgat != null
        ? bankCategories.firstWhere(
            (bank) => bank.label == currentPasgat.bank,
            orElse: () => bankCategories.first,
          )
        : null;

    final fields = [
      FormFieldData(
          label: 'Nama Pasgat',
          controller: nameController,
          hint: '',
          fieldType: FieldType.text,
          isRequired: true),
      FormFieldData(
          label: 'KoPasgat',
          controller: TextEditingController(text: selectedKo?.label ?? ''),
          hint: 'Pilih KoPasgat',
          options: kopasgatCategories
              .map((kopasgat) => kopasgat.label)
              .where((name) => name != null)
              .cast<String>()
              .toList(),
          fieldType: FieldType.dropdown,
          isRequired: true,
          selectedValue: selectedKo?.label,
          selectedId: selectedKo?.value),
      FormFieldData(
          label: 'Tanggal Gabung',
          controller: dateController,
          hint: 'Pilih tanggal',
          fieldType: FieldType.date,
          isRequired: true,
          selectedDate: currentPasgat?.dateJoined),
      FormFieldData(
          label: 'Alamat',
          controller: addressontroller,
          hint: '',
          fieldType: FieldType.textArea,
          isRequired: false),
      FormFieldData(
          label: 'Nama Outlet',
          controller: outletNameController,
          hint: '',
          fieldType: FieldType.text,
          isRequired: true),
      FormFieldData(
          label: 'No. Whatsapp',
          controller: phoneController,
          hint: '',
          fieldType: FieldType.text,
          isRequired: false),
      FormFieldData(
          label: 'Bank',
          controller: TextEditingController(text: selectedBank?.label ?? ''),
          options: bankCategories
              .map((bank) => bank.label)
              .where((name) => name != null)
              .cast<String>() // Ensure it's List<String>
              .toList(),
          hint: 'Pilih Bank',
          fieldType: FieldType.dropdown,
          isRequired: false,
          selectedValue: selectedBank?.label,
          selectedId: selectedBank?.value),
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
                  title:
                      currentPasgat == null ? 'Tambah Pasgat' : 'Edit Pasgat',
                  submitLabel: currentPasgat != null ? 'Save' : 'Submit',
                  isLoading: isSubmitting.value,
                  isAllowed: widget.canUpdate!,
                  onSubmit: () async {
                    bool isValid = fields.every(
                        (field) => field.controller.text.trim().isNotEmpty);

                    if (isValid) {
                      final int? selectedKopasgatId = kopasgatCategories
                          .firstWhere((kopasgat) =>
                              kopasgat.label ==
                              fields
                                  .firstWhere(
                                      (field) => field.label == 'KoPasgat')
                                  .selectedValue)
                          .value;
                      final kopasgat = fields
                              .firstWhere(
                                  (field) => field.label == 'Pilih KoPasgat')
                              .selectedValue ??
                          '';
                      final int? selectedBankId = bankCategories
                          .firstWhere((bank) =>
                              bank.label ==
                              fields
                                  .firstWhere((field) => field.label == 'Bank')
                                  .selectedValue)
                          .value;
                      final bank = fields
                              .firstWhere(
                                  (field) => field.label == 'Pilih Bank')
                              .selectedValue ??
                          '';
                      final date = fields
                              .firstWhere(
                                  (field) => field.label == 'Tanggal Gabung')
                              .selectedDate ??
                          DateTime.now();
                      final pasgatName = nameController.text.trim();
                      final pasgatKo = kopasgat;
                      final pasgatOutlet = outletNameController.text.trim();
                      final pasgatAddress = addressontroller.text.trim();
                      final pasgatPhoneNumber = phoneController.text.trim();
                      final pasgatBank = bank;
                      final pasgatAccount = accountController.text.trim();
                      final pasgatAccountName =
                          accountNameController.text.trim();
                      final pasgatDate = date;

                      final newPasgat = Pasgat(
                          name: pasgatName,
                          address: pasgatAddress,
                          outlet: pasgatOutlet,
                          phoneNumber: int.parse(pasgatPhoneNumber),
                          accountName: pasgatAccountName,
                          accountNumber: int.parse(pasgatAccount),
                          kopasgat: pasgatKo,
                          kopasgatId: selectedKopasgatId,
                          bank: pasgatBank,
                          bankId: selectedBankId,
                          dateJoined: pasgatDate);
                      try {
                        isSubmitting.value = true;
                        String? responseMessage;
                        if (currentPasgat != null) {
                          await _pasgatService.updatePasgat(
                              currentPasgat.id, newPasgat, isSubmitting);
                        } else {
                          await _pasgatService.addPasgat(
                              newPasgat, isSubmitting);
                        }
                        if (context.mounted) {
                          Navigator.pop(context);
                          showResultDialog(
                              context: context,
                              success: true,
                              actionType:
                                  currentPasgat != null ? 'edit' : 'add',
                              customMessage: responseMessage);
                        }
                      } catch (error) {
                        if (context.mounted) {
                          showResultDialog(
                              context: context,
                              success: false,
                              actionType:
                                  currentPasgat != null ? 'edit' : 'add',
                              customMessage: error.toString());
                        }
                      } finally {
                        isSubmitting.value = false;
                      }
                    } else {
                      showResultDialog(
                        context: context,
                        success: false,
                        actionType: currentPasgat != null ? 'edit' : 'add',
                      );
                    }
                  },
                  onDelete: currentPasgat != null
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

                                await _pasgatService.deletePasgat(
                                    currentPasgat.id!, isSubmitting);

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
        ChangeNotifierProvider<PasgatService>(
          create: (_) => _pasgatService,
          child: Consumer<PasgatService>(
            builder: (context, pasgatService, _) {
              if (pasgatService.isLoading && pasgatService.pasgats.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }
              if (pasgatService.pasgats.isEmpty) {
                return const Center(
                  child: CustomDescription(text: 'No Data'),
                );
              }

              return RefreshIndicator(
                  onRefresh: pasgatService.refetchPasgats,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(8),
                    controller: _scrollController,
                    itemCount: pasgatService.pasgats.length +
                        (pasgatService.hasMoreData ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index < pasgatService.pasgats.length) {
                        final pasgat = pasgatService.pasgats[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: GestureDetector(
                            onTap: () => _navigateToForm(pasgat),
                            child: CustomCard(
                                canUpdate: widget.canUpdate,
                                child: ListTile(
                                  title: Text(pasgat.name ?? '-'),
                                  subtitle: Text(pasgat.kopasgat ?? '-'),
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

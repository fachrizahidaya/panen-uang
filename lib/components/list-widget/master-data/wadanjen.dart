import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/button/custom_floating_action_button.dart';
import 'package:panen_uang_app/components/card/custom_card.dart';
import 'package:panen_uang_app/components/custom_description.dart';
import 'package:panen_uang_app/components/form/dynamic_form_bottom_sheet.dart';
import 'package:panen_uang_app/helpers/show_delete_confirmation.dart';
import 'package:panen_uang_app/helpers/show_form_bottom_sheet.dart';
import 'package:panen_uang_app/helpers/show_result_dialog.dart';
import 'package:panen_uang_app/models/master-data/bank_category.dart';
import 'package:panen_uang_app/models/master-data/wadanjen.dart';
import 'package:provider/provider.dart';

class WadanjenListWidget extends StatefulWidget {
  final String apiUrl;
  final String searchQuery;
  final bool? canUpdate;
  final bool? canCreate;

  const WadanjenListWidget(
      {super.key,
      required this.apiUrl,
      required this.searchQuery,
      this.canUpdate,
      this.canCreate});

  @override
  State<WadanjenListWidget> createState() => _WadanjenListWidgetState();
}

class _WadanjenListWidgetState extends State<WadanjenListWidget> {
  late WadanjenService _wadanjenService;
  final ScrollController _scrollController = ScrollController();
  final BankCategoryService _bankCategoryService = BankCategoryService();

  List<BankCategory> bankCategories = [];

  @override
  void initState() {
    super.initState();
    _wadanjenService = WadanjenService();
    _fetchBankCategories();
    _wadanjenService.fetchWadanjens(isInitialLoad: true);

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent - 100 &&
          !_wadanjenService.isLoading &&
          _wadanjenService.hasMoreData) {
        _wadanjenService.fetchWadanjens();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(WadanjenListWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.searchQuery != widget.searchQuery) {
      _wadanjenService.fetchWadanjens(
          isInitialLoad: true, searchQuery: widget.searchQuery);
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

  void _showWaDanjenForm(
    Wadanjen? currentWadanjen,
  ) {
    final TextEditingController nameController =
        TextEditingController(text: currentWadanjen?.name ?? '');
    final TextEditingController addressontroller =
        TextEditingController(text: currentWadanjen?.address ?? '');
    final TextEditingController phoneController = TextEditingController(
        text: currentWadanjen?.phoneNumber != null
            ? currentWadanjen!.phoneNumber.toString()
            : '');
    final TextEditingController accountNameController =
        TextEditingController(text: currentWadanjen?.accountName ?? '');
    final TextEditingController accountController = TextEditingController(
        text: currentWadanjen?.accountNumber != null
            ? currentWadanjen!.accountNumber.toString()
            : '');
    BankCategory? selectedBank = currentWadanjen != null
        ? bankCategories.firstWhere(
            (bank) => bank.label == currentWadanjen.bank,
            orElse: () => bankCategories.first,
          )
        : null;

    final fields = [
      FormFieldData(
          label: 'Nama WaDanjen',
          controller: nameController,
          hint: '',
          fieldType: FieldType.text,
          isRequired: true),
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
          label: '',
          controller: TextEditingController(text: selectedBank?.label ?? ''),
          hint: 'Pilih bank',
          options: bankCategories
              .map((bank) => bank.label)
              .where((label) => label != null)
              .cast<String>() // Ensure it's List<String>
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

    showFormBottomSheet(
      context: context,
      fields: fields,
      isLoading: isSubmitting.value,
      title: currentWadanjen != null ? 'Edit WaDanJen' : 'Tambah WaDanJen',
      submitLabel: currentWadanjen != null ? 'Save' : 'Submit',
      isAllowed: widget.canUpdate!,
      onSubmit: () async {
        if (isSubmitting.value) return;

        bool isValid =
            fields.every((field) => field.controller.text.trim().isNotEmpty);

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
          final wadanjenName = nameController.text.trim();
          final wadanjenAddress = addressontroller.text.trim();
          final wadanjenPhoneNumber = phoneController.text.trim();
          final wadanjenBank = bank;
          final wadanjenAccountName = accountNameController.text.trim();
          final wadanjenAccount = accountController.text.trim();

          final newWadanjen = Wadanjen(
              name: wadanjenName,
              address: wadanjenAddress,
              phoneNumber: int.parse(wadanjenPhoneNumber),
              accountName: wadanjenAccountName,
              bank: wadanjenBank,
              bankId: selectedBankId,
              accountNumber: int.parse(wadanjenAccount));
          try {
            isSubmitting.value = true;
            String? responseMessage;

            if (currentWadanjen != null) {
              await _wadanjenService.updateWadanjen(
                  currentWadanjen.id, newWadanjen, isSubmitting);
            } else {
              await _wadanjenService.addWadanjen(newWadanjen, isSubmitting);
            }
            if (mounted) {
              Navigator.pop(context);
              showResultDialog(
                  context: context,
                  success: true,
                  actionType: currentWadanjen != null ? 'edit' : 'add',
                  customMessage: responseMessage);
            }
          } catch (error) {
            if (mounted) {
              showResultDialog(
                  context: context,
                  success: false,
                  actionType: currentWadanjen != null ? 'edit' : 'add',
                  customMessage: error.toString());
            }
          } finally {
            isSubmitting.value = false;
          }
        } else {
          showResultDialog(
            context: context,
            success: false,
            actionType: currentWadanjen != null ? 'edit' : 'add',
          );
        }
      },
      onDelete: currentWadanjen != null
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

                    await _wadanjenService.deleteWadanjen(
                        currentWadanjen.id!, isSubmitting);
                    if (mounted) {
                      Navigator.pop(context);
                      Navigator.pop(context);
                      showResultDialog(
                          context: context,
                          success: true,
                          actionType: 'delete',
                          customMessage: responseMessage);
                    }
                  } catch (error) {
                    if (mounted) {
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
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<WadanjenService>(
        create: (_) => _wadanjenService,
        child: Stack(
          children: [
            Consumer<WadanjenService>(
              builder: (context, wadanjenService, _) {
                if (wadanjenService.isLoading &&
                    wadanjenService.wadanjens.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (wadanjenService.wadanjens.isEmpty) {
                  return const Center(
                    child: CustomDescription(text: 'No Data'),
                  );
                }

                return RefreshIndicator(
                    onRefresh: wadanjenService.refetchWadanjens,
                    child: ListView.builder(
                      // shrinkWrap: true,
                      // physics: const NeverScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(8),
                      controller: _scrollController,
                      itemCount: wadanjenService.wadanjens.length +
                          (wadanjenService.hasMoreData ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index < wadanjenService.wadanjens.length) {
                          final wadanjen = wadanjenService.wadanjens[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: GestureDetector(
                              onTap: () => _showWaDanjenForm(wadanjen),
                              child: CustomCard(
                                  canUpdate: widget.canUpdate,
                                  child: ListTile(
                                    title: Text(wadanjen.name ?? '-'),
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
            if (widget.canCreate!)
              Positioned(
                  bottom: 16,
                  right: 16,
                  child: CustomFloatingActionButton(
                    onPressed: () => _showWaDanjenForm(null),
                    icon: const Icon(
                      Icons.add,
                      color: Colors.white,
                    ),
                  ))
          ],
        ));
  }
}

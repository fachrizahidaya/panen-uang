import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/button/custom_floating_action_button.dart';
import 'package:panen_uang_app/components/card/custom_card.dart';
import 'package:panen_uang_app/components/custom_description.dart';
import 'package:panen_uang_app/components/form/dynamic_form_bottom_sheet.dart';
import 'package:panen_uang_app/helpers/show_delete_confirmation.dart';
import 'package:panen_uang_app/helpers/show_form_bottom_sheet.dart';
import 'package:panen_uang_app/helpers/show_result_dialog.dart';
import 'package:panen_uang_app/models/master-data/bank_category.dart';
import 'package:panen_uang_app/models/master-data/danjen.dart';
import 'package:provider/provider.dart';

class DanjenListWidget extends StatefulWidget {
  final String apiUrl;
  final String searchQuery;
  final bool? canUpdate;
  final bool? canCreate;

  const DanjenListWidget(
      {super.key,
      required this.apiUrl,
      required this.searchQuery,
      this.canUpdate,
      this.canCreate});

  @override
  State<DanjenListWidget> createState() => _DanjenListWidgetState();
}

class _DanjenListWidgetState extends State<DanjenListWidget> {
  late DanjenService _danjenService;
  final ScrollController _scrollController = ScrollController();
  final BankCategoryService _bankCategoryService = BankCategoryService();

  List<BankCategory> bankCategories = [];

  @override
  void initState() {
    super.initState();
    _danjenService = DanjenService();
    _danjenService.fetchDanjens(isInitialLoad: true);
    _fetchBankCategories();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent - 100 &&
          !_danjenService.isLoading &&
          _danjenService.hasMoreData) {
        _danjenService.fetchDanjens();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(DanjenListWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.searchQuery != widget.searchQuery) {
      _danjenService.fetchDanjens(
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

  void _showDanjenForm(Danjen? currentDanjen) {
    final TextEditingController nameController =
        TextEditingController(text: currentDanjen?.name ?? '');
    final TextEditingController addressontroller =
        TextEditingController(text: currentDanjen?.address ?? '');
    final TextEditingController phoneController = TextEditingController(
        text: currentDanjen?.phoneNumber != null
            ? currentDanjen!.phoneNumber.toString()
            : '');
    final TextEditingController accountNameController =
        TextEditingController(text: currentDanjen?.accountName ?? '');
    final TextEditingController accountController = TextEditingController(
        text: currentDanjen?.accountNumber != null
            ? currentDanjen!.accountNumber.toString()
            : '');

    BankCategory? selectedBank = currentDanjen != null
        ? bankCategories.firstWhere(
            (bank) => bank.label == currentDanjen.bank,
            orElse: () => bankCategories.first,
          )
        : null;

    final fields = [
      FormFieldData(
          label: 'Nama DanJen',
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
          label: 'Bank',
          controller: TextEditingController(text: selectedBank?.label ?? ''),
          hint: 'Pilih bank',
          options: bankCategories
              .map((bank) => bank.label)
              .where((name) => name != null)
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
      title: currentDanjen != null ? 'Edit DanJen' : 'Tambah DanJen',
      submitLabel: currentDanjen != null ? 'Save' : 'Submit',
      isLoading: isSubmitting.value,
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
          final danjenName = nameController.text.trim();
          final danjenAddress = addressontroller.text.trim();
          final danjenPhoneNumber = phoneController.text.trim();
          final danjenBank = bank;
          final danjenAccountName = accountNameController.text.trim();
          final danjenAccount = accountController.text.trim();

          final newDanjen = Danjen(
              name: danjenName,
              address: danjenAddress,
              bank: danjenBank,
              bankId: selectedBankId,
              phoneNumber: int.parse(danjenPhoneNumber),
              accountName: danjenAccountName,
              accountNumber: int.parse(danjenAccount));
          try {
            isSubmitting.value = true;
            String? responseMessage;

            if (currentDanjen != null) {
              await _danjenService.updateDanjen(
                  currentDanjen.id, newDanjen, isSubmitting);
            } else {
              await _danjenService.addDanjen(newDanjen, isSubmitting);
            }

            if (mounted) {
              Navigator.pop(context);
              showResultDialog(
                  context: context,
                  success: true,
                  actionType: currentDanjen != null ? 'edit' : 'add',
                  customMessage: responseMessage);
            }
          } catch (error) {
            if (mounted) {
              showResultDialog(
                  context: context,
                  success: false,
                  actionType: currentDanjen != null ? 'edit' : 'add',
                  customMessage: error.toString());
            }
          } finally {
            isSubmitting.value = false;
          }
        } else {
          showResultDialog(
            context: context,
            success: false,
            actionType: currentDanjen != null ? 'edit' : 'add',
          );
        }
      },
      onDelete: currentDanjen != null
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

                    await _danjenService.deleteDanjen(
                        currentDanjen.id!, isSubmitting);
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
    return Stack(
      children: [
        ChangeNotifierProvider<DanjenService>(
          create: (_) => _danjenService,
          child: Consumer<DanjenService>(
            builder: (context, danjenService, _) {
              if (danjenService.isLoading && danjenService.danjens.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }

              if (danjenService.danjens.isEmpty) {
                return const Center(
                  child: CustomDescription(text: 'No Data'),
                );
              }

              return RefreshIndicator(
                  onRefresh: danjenService.refetchDanjens,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(8),
                    controller: _scrollController,
                    itemCount: danjenService.danjens.length +
                        (danjenService.hasMoreData ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index < danjenService.danjens.length) {
                        final danjen = danjenService.danjens[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: GestureDetector(
                            onTap: () => _showDanjenForm(danjen),
                            child: CustomCard(
                                canUpdate: widget.canUpdate,
                                child: ListTile(
                                  title: Text(danjen.name ?? '-'),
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
                onPressed: () => _showDanjenForm(null),
                icon: const Icon(
                  Icons.add,
                  color: Colors.white,
                ),
              ))
      ],
    );
  }
}

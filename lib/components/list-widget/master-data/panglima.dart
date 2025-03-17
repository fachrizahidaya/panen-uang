import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/button/custom_floating_action_button.dart';
import 'package:panen_uang_app/components/card/custom_card.dart';
import 'package:panen_uang_app/components/custom_description.dart';
import 'package:panen_uang_app/components/form/dynamic_form_bottom_sheet.dart';
import 'package:panen_uang_app/helpers/show_delete_confirmation.dart';
import 'package:panen_uang_app/helpers/show_form_bottom_sheet.dart';
import 'package:panen_uang_app/helpers/show_result_dialog.dart';
import 'package:panen_uang_app/models/master-data/bank_category.dart';
import 'package:panen_uang_app/models/master-data/panglima.dart';
import 'package:provider/provider.dart';

class PanglimaListWidget extends StatefulWidget {
  final String apiUrl;
  final String searchQuery;
  final bool? canUpdate;
  final bool? canCreate;

  const PanglimaListWidget(
      {super.key,
      required this.apiUrl,
      required this.searchQuery,
      this.canUpdate,
      this.canCreate});

  @override
  State<PanglimaListWidget> createState() => _PanglimaListWidgetState();
}

class _PanglimaListWidgetState extends State<PanglimaListWidget> {
  late PanglimaService _panglimaService;
  final ScrollController _scrollController = ScrollController();
  final BankCategoryService _bankCategoryService = BankCategoryService();

  List<BankCategory> bankCategories = [];

  @override
  void initState() {
    super.initState();
    _panglimaService = PanglimaService();
    _fetchBankCategories();
    _panglimaService.fetchPanglimas(
      isInitialLoad: true,
    );

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent - 100 &&
          !_panglimaService.isLoading &&
          _panglimaService.hasMoreData) {
        _panglimaService.fetchPanglimas();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(PanglimaListWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.searchQuery != widget.searchQuery) {
      _panglimaService.fetchPanglimas(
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

  void _showPanglimaForm(Panglima? currentPanglima) {
    final TextEditingController nameController =
        TextEditingController(text: currentPanglima?.name ?? '');
    final TextEditingController addressController =
        TextEditingController(text: currentPanglima?.address ?? '');
    final TextEditingController phoneController = TextEditingController(
        text: currentPanglima?.phoneNumber != null
            ? currentPanglima!.phoneNumber.toString()
            : '');
    final TextEditingController accountController = TextEditingController(
        text: currentPanglima?.accountNumber != null
            ? currentPanglima!.accountNumber.toString()
            : '');
    final TextEditingController accountNameController =
        TextEditingController(text: currentPanglima?.accountName ?? '');

    BankCategory? selectedBank = currentPanglima != null
        ? bankCategories.firstWhere(
            (bank) => bank.label == currentPanglima.bank,
            orElse: () => bankCategories.first,
          )
        : null;

    final fields = [
      FormFieldData(
          label: 'Nama Panglima',
          controller: nameController,
          hint: '',
          fieldType: FieldType.text,
          isRequired: true),
      FormFieldData(
          label: 'Alamat',
          controller: addressController,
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
            .where((label) => label != null)
            .cast<String>() // Ensure it's List<String>
            .toList(),
        fieldType: FieldType.dropdown,
        isRequired: false,
        selectedValue: selectedBank?.label,
      ),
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
      title: currentPanglima != null ? 'Edit Panglima' : 'Tambah Panglima',
      submitLabel: currentPanglima != null ? 'Save' : 'Submit',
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
          final panglimaName = nameController.text.trim();
          final panglimaAddress = addressController.text.trim();
          final panglimaPhoneNumber = phoneController.text.trim();
          final panglimaBank = bank;
          final panglimaAccountName = accountNameController.text.trim();
          final panglimaAccount = accountController.text.trim();

          final newPanglima = Panglima(
              name: panglimaName,
              address: panglimaAddress,
              phoneNumber: int.parse(panglimaPhoneNumber),
              accountName: panglimaAccountName,
              accountNumber: int.parse(panglimaAccount),
              bank: panglimaBank,
              bankId: selectedBankId);

          try {
            isSubmitting.value = true;
            String? responseMessage;

            if (currentPanglima != null) {
              await _panglimaService.updatePanglima(
                  currentPanglima.id, newPanglima, isSubmitting);
            } else {
              await _panglimaService.addPanglima(newPanglima, isSubmitting);
            }

            _panglimaService.fetchPanglimas(isInitialLoad: true);

            if (mounted) {
              Navigator.pop(context);
              showResultDialog(
                  context: context,
                  success: true,
                  actionType: currentPanglima != null ? 'edit' : 'add',
                  customMessage: responseMessage);
            }
          } catch (error) {
            if (mounted) {
              showResultDialog(
                  context: context,
                  success: false,
                  actionType: currentPanglima != null ? 'edit' : 'add',
                  customMessage: error.toString());
            }
          } finally {
            isSubmitting.value = false;
          }
        } else {
          showResultDialog(
            context: context,
            success: false,
            actionType: currentPanglima != null ? 'edit' : 'add',
          );
        }
      },
      onDelete: currentPanglima != null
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

                    await _panglimaService.deletePanglima(
                        currentPanglima.id!, isSubmitting);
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
        ChangeNotifierProvider<PanglimaService>(
          create: (_) => _panglimaService,
          child: Consumer<PanglimaService>(
            builder: (context, panglimaService, _) {
              if (panglimaService.isLoading &&
                  panglimaService.panglimas.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }
              if (panglimaService.panglimas.isEmpty) {
                return const Center(
                  child: CustomDescription(text: 'No Data'),
                );
              }

              return RefreshIndicator(
                onRefresh: panglimaService.refetchPanglimas,
                child: ListView.builder(
                  padding: const EdgeInsets.all(8),
                  controller: _scrollController,
                  itemCount: panglimaService.panglimas.length +
                      (panglimaService.hasMoreData ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index < panglimaService.panglimas.length) {
                      final panglima = panglimaService.panglimas[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: GestureDetector(
                          onTap: () => _showPanglimaForm(panglima),
                          child: CustomCard(
                              canUpdate: widget.canUpdate,
                              child: ListTile(
                                title: Text(panglima.name ?? '-'),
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
                ),
              );
            },
          ),
        ),
        if (widget.canCreate!)
          Positioned(
              bottom: 16,
              right: 16,
              child: CustomFloatingActionButton(
                  onPressed: () => _showPanglimaForm(null),
                  icon: const Icon(
                    Icons.add,
                    color: Colors.white,
                  )))
      ],
    );
  }
}

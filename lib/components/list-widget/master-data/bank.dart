import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/button/custom_floating_action_button.dart';
import 'package:panen_uang_app/components/card/custom_card.dart';
import 'package:panen_uang_app/components/custom_description.dart';
import 'package:panen_uang_app/components/form/dynamic_form_bottom_sheet.dart';
import 'package:panen_uang_app/helpers/show_delete_confirmation.dart';
import 'package:panen_uang_app/helpers/show_form_bottom_sheet.dart';
import 'package:panen_uang_app/helpers/show_result_dialog.dart';
import 'package:panen_uang_app/models/master-data/bank.dart';
import 'package:provider/provider.dart';

class BankListWidget extends StatefulWidget {
  final String apiUrl;
  final String searchQuery;
  final bool? canUpdate;
  final bool? canCreate;

  const BankListWidget(
      {super.key,
      required this.apiUrl,
      required this.searchQuery,
      this.canUpdate,
      this.canCreate});

  @override
  State<BankListWidget> createState() => _BankListWidgetState();
}

class _BankListWidgetState extends State<BankListWidget> {
  late BankService _bankService;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _bankService = BankService();
    _bankService.fetchBanks(isInitialLoad: true);

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent - 100 &&
          !_bankService.isLoading &&
          _bankService.hasMoreData) {
        // Trigger lazy loading when reaching near the bottom of the list
        _bankService.fetchBanks();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(BankListWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.searchQuery != widget.searchQuery) {
      _bankService.fetchBanks(
          isInitialLoad: true, searchQuery: widget.searchQuery);
    }
  }

  void _showBankForm(Bank? currentBank) {
    final TextEditingController nameController =
        TextEditingController(text: currentBank?.name);

    final fields = [
      FormFieldData(
          label: 'Nama Bank',
          controller: nameController,
          hint: '',
          fieldType: FieldType.text,
          isRequired: true),
    ];

    final isSubmitting = ValueNotifier<bool>(false);

    showFormBottomSheet(
        context: context,
        fields: fields,
        title: currentBank != null ? 'Edit Bank' : 'Tambah Bank',
        submitLabel: currentBank != null ? 'Save' : 'Submit',
        isLoading: isSubmitting.value,
        onSubmit: () async {
          if (isSubmitting.value) return;

          bool isValid =
              fields.every((field) => field.controller.text.trim().isNotEmpty);

          if (isValid) {
            final bankName = nameController.text.trim();
            final newBank = Bank(name: bankName);

            try {
              isSubmitting.value = true;
              String? responseMessage;

              if (currentBank != null) {
                await _bankService.updateBank(
                    currentBank.id, newBank, isSubmitting);
              } else {
                await _bankService.addBank(newBank, isSubmitting);
              }

              if (mounted) {
                Navigator.pop(context);
                showResultDialog(
                    context: context,
                    success: true,
                    actionType: currentBank != null ? 'edit' : 'add',
                    customMessage: responseMessage);
              }
            } catch (error) {
              if (mounted) {
                showResultDialog(
                    context: context,
                    success: false,
                    actionType: currentBank != null ? 'edit' : 'add',
                    customMessage: error.toString());
              }
            } finally {
              isSubmitting.value = false;
            }
          } else {
            showResultDialog(
                context: context,
                success: false,
                actionType: currentBank != null ? 'edit' : 'add');
          }
        },
        onDelete: currentBank != null
            ? () {
                showDeleteConfirmationDialog(
                    title: 'Delete',
                    message: 'Anda yakin ingin menghapus data ini?',
                    context: context,
                    isLoading: isSubmitting.value,
                    onConfirm: () async {
                      if (isSubmitting.value) return;

                      try {
                        isSubmitting.value = true;
                        String? responseMessage;

                        await _bankService.deleteBank(
                            currentBank.id!, isSubmitting);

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
                    });
              }
            : null);
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<BankService>(
        create: (_) => _bankService,
        child: Stack(
          children: [
            Consumer<BankService>(
              builder: (context, bankService, _) {
                if (bankService.isLoading && bankService.banks.isEmpty) {
                  // Show loading indicator while initially loading data
                  return const Center(child: CircularProgressIndicator());
                }

                if (bankService.banks.isEmpty) {
                  return const Center(
                    child: CustomDescription(text: 'No Data'),
                  );
                }

                return RefreshIndicator(
                    onRefresh: bankService.refetchBanks, // Pull-to-refresh
                    child: ListView.builder(
                      padding: const EdgeInsets.all(8),
                      controller: _scrollController,
                      itemCount: bankService.banks.length +
                          (bankService.hasMoreData ? 1 : 0), // +1 for lazy load
                      itemBuilder: (context, index) {
                        if (index < bankService.banks.length) {
                          // Render area item
                          final bank = bankService.banks[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: GestureDetector(
                              onTap: () => _showBankForm(bank),
                              child: CustomCard(
                                  canUpdate: widget.canUpdate,
                                  child: ListTile(
                                    title: Text(bank.name ?? '-'),
                                  )),
                            ),
                          );
                        } else {
                          // Trigger lazy loading when reaching the end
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
                    onPressed: () => _showBankForm(null),
                    icon: const Icon(
                      Icons.add,
                      color: Colors.white,
                    ),
                  ))
          ],
        ));
  }
}

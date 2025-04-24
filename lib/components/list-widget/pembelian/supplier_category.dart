import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/button/custom_floating_action_button.dart';
import 'package:panen_uang_app/components/card/custom_card.dart';
import 'package:panen_uang_app/components/custom_description.dart';
import 'package:panen_uang_app/components/form/dynamic_form_bottom_sheet.dart';
import 'package:panen_uang_app/helpers/show_delete_confirmation.dart';
import 'package:panen_uang_app/helpers/show_form_bottom_sheet.dart';
import 'package:panen_uang_app/helpers/show_result_dialog.dart';
import 'package:panen_uang_app/models/pembelian/supplier_category.dart';
import 'package:provider/provider.dart';

class SupplierCategoryListWidget extends StatefulWidget {
  final String apiUrl;

  final String searchQuery;
  final bool? canUpdate;
  final bool? canCreate;

  const SupplierCategoryListWidget(
      {super.key,
      required this.apiUrl,
      required this.searchQuery,
      this.canUpdate,
      this.canCreate});

  @override
  State<SupplierCategoryListWidget> createState() =>
      _SupplierCategoryListWidgetState();
}

class _SupplierCategoryListWidgetState
    extends State<SupplierCategoryListWidget> {
  late SupplierCategoryService _supplierCategoryService;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _supplierCategoryService = SupplierCategoryService();
    _supplierCategoryService.fetchSupplierCategories(isInitialLoad: true);

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent - 100 &&
          !_supplierCategoryService.isLoading &&
          _supplierCategoryService.hasMoreData) {
        _supplierCategoryService.fetchSupplierCategories();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(SupplierCategoryListWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.searchQuery != widget.searchQuery) {
      _supplierCategoryService.fetchSupplierCategories(
          isInitialLoad: true, searchQuery: widget.searchQuery);
    }
  }

  void _showSupplierCategoryForm(
    SupplierCategory? currentSupplierCategory,
  ) {
    final TextEditingController nameController =
        TextEditingController(text: currentSupplierCategory?.name ?? '');
    final TextEditingController isActiveController = TextEditingController(
      text: (currentSupplierCategory?.isActive ?? 0) == 1 ? '1' : '0',
    );

    final fields = [
      FormFieldData(
          label: 'Nama Kategori',
          controller: nameController,
          hint: '',
          fieldType: FieldType.text,
          isRequired: true),
      FormFieldData(
          label: 'Aktif',
          controller: isActiveController,
          hint: '',
          fieldType: FieldType.switchField,
          isRequired: false),
    ];

    final isSubmitting = ValueNotifier<bool>(false);

    showFormBottomSheet(
      context: context,
      fields: fields,
      isLoading: isSubmitting.value,
      title:
          currentSupplierCategory != null ? 'Edit Kategori' : 'Tambah Kategori',
      submitLabel: currentSupplierCategory != null ? 'Save' : 'Submit',
      isAllowed: widget.canUpdate!,
      onSubmit: () async {
        if (isSubmitting.value) return;

        bool isValid =
            fields.every((field) => field.controller.text.trim().isNotEmpty);

        if (isValid) {
          final supplierCategoryName = nameController.text.trim();
          final supplierCategoryStatus =
              int.parse(isActiveController.text.trim());

          final newSupplierCategory = SupplierCategory(
              name: supplierCategoryName, isActive: supplierCategoryStatus);

          try {
            isSubmitting.value = true;
            String? responseMessage;

            if (currentSupplierCategory != null) {
              await _supplierCategoryService.updateSupplierCategory(
                  currentSupplierCategory.id,
                  newSupplierCategory,
                  isSubmitting);
            } else {
              await _supplierCategoryService.addSupplierCategory(
                  newSupplierCategory, isSubmitting);
            }
            if (mounted) {
              Navigator.pop(context);
              showResultDialog(
                  context: context,
                  success: true,
                  actionType: currentSupplierCategory != null ? 'edit' : 'add',
                  customMessage: responseMessage);
            }
          } catch (error) {
            if (mounted) {
              showResultDialog(
                  context: context,
                  success: false,
                  actionType: currentSupplierCategory != null ? 'edit' : 'add',
                  customMessage: error.toString());
            }
          } finally {
            isSubmitting.value = false;
          }
        } else {
          showResultDialog(
              context: context,
              success: false,
              actionType: currentSupplierCategory != null ? 'edit' : 'add');
        }
      },
      onDelete: currentSupplierCategory != null
          ? () => showDeleteConfirmationDialog(
                context: context,
                title: 'Delete',
                isLoading: isSubmitting.value,
                message: 'Anda yakin ingin menghapus data ini?',
                onConfirm: () async {
                  if (isSubmitting.value) return;

                  try {
                    isSubmitting.value = true;
                    String? responseMessage;

                    await _supplierCategoryService.deleteSupplierCategory(
                        currentSupplierCategory.id!, isSubmitting);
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
        ChangeNotifierProvider<SupplierCategoryService>(
          create: (_) => _supplierCategoryService,
          child: Consumer<SupplierCategoryService>(
            builder: (context, supplierCategoryService, _) {
              if (supplierCategoryService.isLoading &&
                  supplierCategoryService.supplierCategories.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }
              if (supplierCategoryService.supplierCategories.isEmpty) {
                return const Center(
                  child: CustomDescription(text: 'No Data'),
                );
              }

              return RefreshIndicator(
                  onRefresh: supplierCategoryService.refetchSupplierCategories,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(8),
                    controller: _scrollController,
                    itemCount:
                        supplierCategoryService.supplierCategories.length +
                            (supplierCategoryService.hasMoreData ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index <
                          supplierCategoryService.supplierCategories.length) {
                        final category =
                            supplierCategoryService.supplierCategories[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: GestureDetector(
                            onTap: () => _showSupplierCategoryForm(category),
                            child: CustomCard(
                                canUpdate: widget.canUpdate,
                                child: ListTile(
                                  title: Text(category.name ?? '-'),
                                  subtitle: Text(category.isActive == 1
                                      ? 'Aktif'
                                      : 'Tidak Aktif'),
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
                onPressed: () => _showSupplierCategoryForm(null),
                icon: const Icon(
                  Icons.add,
                  color: Colors.white,
                ),
              ))
      ],
    );
  }
}

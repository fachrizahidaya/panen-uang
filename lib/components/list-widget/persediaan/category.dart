import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/button/custom_floating_action_button.dart';
import 'package:panen_uang_app/components/card/custom_card.dart';
import 'package:panen_uang_app/components/custom_description.dart';
import 'package:panen_uang_app/components/form/dynamic_form_bottom_sheet.dart';
import 'package:panen_uang_app/helpers/show_delete_confirmation.dart';
import 'package:panen_uang_app/helpers/show_form_bottom_sheet.dart';
import 'package:panen_uang_app/helpers/show_result_dialog.dart';
import 'package:panen_uang_app/models/persediaan/category.dart';
import 'package:provider/provider.dart';

class CategoryListWidget extends StatefulWidget {
  final String apiUrl;
  final String searchQuery;
  final bool? canUpdate;
  final bool? canCreate;

  const CategoryListWidget(
      {super.key,
      required this.apiUrl,
      required this.searchQuery,
      this.canUpdate,
      this.canCreate});

  @override
  State<CategoryListWidget> createState() => _CategoryListWidgetState();
}

class _CategoryListWidgetState extends State<CategoryListWidget> {
  late CategoryService _categoryService;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _categoryService = CategoryService();
    _categoryService.fetchCategories(isInitialLoad: true);

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent - 100 &&
          !_categoryService.isLoading &&
          _categoryService.hasMoreData) {
        _categoryService.fetchCategories();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(CategoryListWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.searchQuery != widget.searchQuery) {
      _categoryService.fetchCategories(
          isInitialLoad: true, searchQuery: widget.searchQuery);
    }
  }

  void _showCategoryForm(
    Category? currentCategory,
  ) {
    final TextEditingController nameController =
        TextEditingController(text: currentCategory?.name ?? '');
    final TextEditingController isActiveController = TextEditingController(
      text: (currentCategory?.isActive ?? 0) == 1 ? '1' : '0',
    );

    final fields = [
      FormFieldData(
          label: 'Nama Kategori',
          controller: nameController,
          hint: '',
          fieldType: FieldType.text,
          isRequired: true,
          isAllowed: widget.canUpdate!),
      FormFieldData(
          label: 'Aktif',
          controller: isActiveController,
          hint: '',
          fieldType: FieldType.switchField,
          isRequired: false,
          isAllowed: widget.canUpdate!),
    ];

    final isSubmitting = ValueNotifier<bool>(false);

    showFormBottomSheet(
      context: context,
      fields: fields,
      isLoading: isSubmitting.value,
      title: currentCategory != null ? 'Edit Kategori' : 'Tambah Kategori',
      submitLabel: currentCategory != null ? 'Save' : 'Submit',
      isAllowed: widget.canUpdate!,
      onSubmit: () async {
        if (isSubmitting.value) return;

        bool isValid =
            fields.every((field) => field.controller.text.trim().isNotEmpty);

        if (isValid) {
          final categoryName = nameController.text.trim();
          final categoryStatus = int.parse(isActiveController.text.trim());

          final newCategory =
              Category(name: categoryName, isActive: categoryStatus);

          try {
            isSubmitting.value = true;
            String? responseMessage;

            if (currentCategory != null) {
              await _categoryService.updateCategory(
                  currentCategory.id, newCategory, isSubmitting);
            } else {
              await _categoryService.addCategory(newCategory, isSubmitting);
            }
            if (mounted) {
              Navigator.pop(context);
              showResultDialog(
                  context: context,
                  success: true,
                  actionType: currentCategory != null ? 'edit' : 'add',
                  customMessage: responseMessage);
            }
          } catch (error) {
            if (mounted) {
              showResultDialog(
                  context: context,
                  success: false,
                  actionType: currentCategory != null ? 'edit' : 'add',
                  customMessage: error.toString());
            }
          } finally {
            isSubmitting.value = false;
          }
        } else {
          showResultDialog(
              context: context,
              success: false,
              actionType: currentCategory != null ? 'edit' : 'add');
        }
      },
      onDelete: currentCategory != null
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

                    await _categoryService.deleteCategory(
                        currentCategory.id!, isSubmitting);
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
        ChangeNotifierProvider<CategoryService>(
          create: (_) => _categoryService,
          child: Consumer<CategoryService>(
            builder: (context, categoryService, _) {
              if (categoryService.isLoading &&
                  categoryService.categories.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }
              if (categoryService.categories.isEmpty) {
                return const Center(
                  child: CustomDescription(text: 'No Data'),
                );
              }

              return RefreshIndicator(
                  onRefresh: categoryService.refetchCategories,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(8),
                    controller: _scrollController,
                    itemCount: categoryService.categories.length +
                        (categoryService.hasMoreData ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index < categoryService.categories.length) {
                        final category = categoryService.categories[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: GestureDetector(
                            onTap: () => _showCategoryForm(category),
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
                onPressed: () => _showCategoryForm(null),
                icon: const Icon(
                  Icons.add,
                  color: Colors.white,
                ),
              ))
      ],
    );
  }
}

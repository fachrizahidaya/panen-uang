import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/button/custom_floating_action_button.dart';
import 'package:panen_uang_app/components/card/custom_card.dart';
import 'package:panen_uang_app/components/custom_description.dart';
import 'package:panen_uang_app/components/form/dynamic_form_bottom_sheet.dart';
import 'package:panen_uang_app/helpers/show_delete_confirmation.dart';
import 'package:panen_uang_app/helpers/show_form_bottom_sheet.dart';
import 'package:panen_uang_app/helpers/show_result_dialog.dart';
import 'package:panen_uang_app/models/persediaan/user_category.dart';
import 'package:panen_uang_app/models/persediaan/warehouse.dart';
import 'package:panen_uang_app/models/persediaan/warehouse_category.dart';
import 'package:provider/provider.dart';

class WarehouseListWidget extends StatefulWidget {
  final String apiUrl;
  final String searchQuery;
  final int? warehouseCategoryId;
  final bool? canUpdate;
  final bool? canCreate;

  const WarehouseListWidget(
      {super.key,
      required this.apiUrl,
      required this.searchQuery,
      this.warehouseCategoryId,
      this.canUpdate,
      this.canCreate});

  @override
  State<WarehouseListWidget> createState() => _WarehouseListWidgetState();
}

class _WarehouseListWidgetState extends State<WarehouseListWidget> {
  late WarehouseService _warehouseService;
  final ScrollController _scrollController = ScrollController();
  final WarehouseCategoryService _warehouseCategoryService =
      WarehouseCategoryService();
  final UserCategoryService _userCategoryService = UserCategoryService();

  List<WarehouseCategory> warehouseCategories = [];
  List<UserCategory> userCategories = [];

  @override
  void initState() {
    super.initState();
    _warehouseService = WarehouseService();
    _warehouseService.fetchWarehouses(isInitialLoad: true);
    _fetchWarehouseCategories();
    _fetchUserCategories();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent - 100 &&
          !_warehouseService.isLoading &&
          _warehouseService.hasMoreData) {
        _warehouseService.fetchWarehouses();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(WarehouseListWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.searchQuery != widget.searchQuery ||
        oldWidget.warehouseCategoryId != widget.warehouseCategoryId) {
      _warehouseService.fetchWarehouses(
          isInitialLoad: true,
          searchQuery: widget.searchQuery,
          warehouseCategoryId: widget.warehouseCategoryId);
    }
  }

  Future<void> _fetchWarehouseCategories() async {
    try {
      await _warehouseCategoryService.fetchWarehouseCategories(
          isInitialLoad: true);
      setState(() {
        warehouseCategories = _warehouseCategoryService.warehouseCategories;
      });
    } catch (e) {
      throw Exception("Error fetching categories: $e");
    }
  }

  Future<void> _fetchUserCategories() async {
    try {
      await _userCategoryService.fetchUsers(isInitialLoad: true);
      setState(() {
        userCategories = _userCategoryService.users;
      });
    } catch (e) {
      throw Exception("Error fetching categories: $e");
    }
  }

  void _showWarehouseForm(Warehouse? currentWarehouse) {
    final TextEditingController nameController =
        TextEditingController(text: currentWarehouse?.name ?? '');

    WarehouseCategory? selectedCategory = currentWarehouse != null
        ? warehouseCategories.firstWhere(
            (category) => category.label == currentWarehouse.category,
            orElse: () => warehouseCategories.first,
          )
        : null;

    UserCategory? selectedUser = currentWarehouse != null
        ? userCategories.firstWhere(
            (user) => user.label == currentWarehouse.user,
            orElse: () => userCategories.first,
          )
        : null;

    final fields = [
      FormFieldData(
          label: 'Nama Gudang',
          controller: nameController,
          hint: '',
          fieldType: FieldType.text,
          isRequired: true,
          isAllowed: widget.canUpdate!),
      FormFieldData(
          label: 'Kategori Gudang',
          controller:
              TextEditingController(text: selectedCategory?.label ?? ''),
          hint: 'Pilih kategori',
          options: warehouseCategories
              .map((category) => category.label)
              .where((label) => label != null)
              .cast<String>()
              .toList(),
          fieldType: FieldType.dropdown,
          isRequired: true,
          selectedValue: selectedCategory?.label,
          isAllowed: widget.canUpdate!),
      FormFieldData(
          label: 'User',
          controller: TextEditingController(text: selectedUser?.label ?? ''),
          hint: 'Pilih user',
          options: userCategories
              .map((category) => category.label)
              .where((label) => label != null)
              .cast<String>()
              .toList(),
          fieldType: FieldType.dropdown,
          isRequired: true,
          isAllowed: widget.canUpdate!,
          selectedValue: selectedUser?.label),
    ];

    final isSubmitting = ValueNotifier<bool>(false);

    showFormBottomSheet(
      context: context,
      fields: fields,
      title: currentWarehouse != null ? 'Edit Gudang' : 'Tambah Gudang',
      submitLabel: currentWarehouse != null ? 'Save' : 'Submit',
      isLoading: isSubmitting.value,
      isAllowed: widget.canUpdate!,
      onSubmit: () async {
        if (isSubmitting.value) return;

        bool isValid =
            fields.every((field) => field.controller.text.trim().isNotEmpty);

        if (isValid) {
          final warehouseName = nameController.text.trim();
          final int? selectedCategoryId = warehouseCategories
              .firstWhere((category) =>
                  category.label ==
                  fields
                      .firstWhere((field) => field.label == 'Kategori Gudang')
                      .selectedValue)
              .value;
          final int? selectedUserId = userCategories
              .firstWhere((category) =>
                  category.label ==
                  fields
                      .firstWhere((field) => field.label == 'User')
                      .selectedValue)
              .value;
          final warehouseCategory = fields
                  .firstWhere((field) => field.label == 'Kategori Gudang')
                  .selectedValue ??
              '';
          final warehouseUser = fields
                  .firstWhere((field) => field.label == 'User')
                  .selectedValue ??
              '';
          final newWarehouse = Warehouse(
              name: warehouseName,
              categoryId: selectedCategoryId,
              category: warehouseCategory,
              user: warehouseUser,
              userId: selectedUserId);

          try {
            isSubmitting.value = true;
            String? responseMessage;

            if (currentWarehouse != null) {
              await _warehouseService.updateWarehouse(
                  currentWarehouse.id, newWarehouse, isSubmitting);
            } else {
              await _warehouseService.addWarehouse(newWarehouse, isSubmitting);
            }
            if (mounted) {
              Navigator.pop(context);
              showResultDialog(
                  context: context,
                  success: true,
                  actionType: currentWarehouse != null ? 'edit' : 'add',
                  customMessage: responseMessage);
            }
          } catch (error) {
            if (mounted) {
              showResultDialog(
                  context: context,
                  success: false,
                  actionType: currentWarehouse != null ? 'edit' : 'add',
                  customMessage: error.toString());
            }
          } finally {
            isSubmitting.value = false;
          }
        } else {
          showResultDialog(
              context: context,
              success: false,
              actionType: currentWarehouse != null ? 'edit' : 'add');
        }
      },
      onDelete: currentWarehouse != null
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

                    await _warehouseService.deleteWarehouse(
                        currentWarehouse.id, isSubmitting);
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
        ChangeNotifierProvider<WarehouseService>(
          create: (_) => _warehouseService,
          child: Consumer<WarehouseService>(
            builder: (context, warehouseService, _) {
              if (warehouseService.isLoading &&
                  warehouseService.warehouses.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }
              if (warehouseService.warehouses.isEmpty) {
                return const Center(
                  child: CustomDescription(text: 'No Data'),
                );
              }

              return RefreshIndicator(
                  onRefresh: warehouseService.refetchWarehouses,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(8),
                    controller: _scrollController,
                    itemCount: warehouseService.warehouses.length +
                        (warehouseService.hasMoreData ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index < warehouseService.warehouses.length) {
                        final warehouse = warehouseService.warehouses[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: GestureDetector(
                            onTap: () => _showWarehouseForm(warehouse),
                            child: CustomCard(
                              canUpdate: widget.canUpdate,
                              child: ListTile(
                                title: Text(
                                  warehouse.name ?? '-',
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                ),
                                subtitle: Text(
                                  warehouse.category ?? '-',
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                ),
                              ),
                            ),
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
                onPressed: () => _showWarehouseForm(null),
                icon: const Icon(
                  Icons.add,
                  color: Colors.white,
                ),
              ))
      ],
    );
  }
}

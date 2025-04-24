import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:panen_uang_app/components/button/custom_floating_action_button.dart';
import 'package:panen_uang_app/components/form/dynamic_form_screen.dart';
import 'package:panen_uang_app/components/layout/top/custom_app_bar.dart';
import 'package:panen_uang_app/components/list-widget/pembelian/supplier.dart';
import 'package:panen_uang_app/components/sheet/custom_filter_bottom_sheet.dart';
import 'package:panen_uang_app/helpers/auth/role_check.dart';
import 'package:panen_uang_app/helpers/show_delete_confirmation.dart';
import 'package:panen_uang_app/helpers/show_result_dialog.dart';
import 'package:panen_uang_app/models/pembelian/supplier.dart';
import 'package:panen_uang_app/models/pembelian/supplier_category.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class SupplierScreen extends StatefulWidget {
  const SupplierScreen({super.key});

  @override
  State<SupplierScreen> createState() => _SupplierScreenState();
}

class _SupplierScreenState extends State<SupplierScreen> {
  final SupplierService _supplierService = SupplierService();
  final SupplierCategoryService _supplierCategoryService =
      SupplierCategoryService();
  String _searchQuery = '';
  List<SupplierCategory> supplierCategories = [];
  final RoleService _roleService = RoleService();
  final RoleCheck _roleCheck = RoleCheck();

  bool _canCreate = false;
  bool _canUpdate = false;
  int? _selectedCategoryId;

  @override
  void initState() {
    super.initState();
    _supplierService.fetchSuppliers(isInitialLoad: true);
    _fetchSupplierCategories();
    _initializeRoles();
  }

  Future<void> _initializeRoles() async {
    try {
      await _roleService.fetchRole();
      await _roleCheck.loadRoles();

      setState(() {
        _canCreate = _roleCheck.checkRole("Gudang", "create");
        _canUpdate = _roleCheck.checkRole('Gudang', 'update');
      });
    } catch (e) {
      throw Exception('Error initializing roles: $e');
    }
  }

  void _onSearchChanged(String value) {
    setState(() {
      _searchQuery = value;
    });
    _supplierService.fetchSuppliers(
        isInitialLoad: true, searchQuery: _searchQuery);
  }

  void setCategoryId(int value) {
    _supplierService.fetchSuppliers(isInitialLoad: true, categoryId: value);
  }

  Future<List<DropdownMenuItem<int>>> _fetchCategoriesOptions(
      String url) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('access_token');

      final response = await http.get(Uri.parse(url), headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json'
      });
      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        final List<dynamic> dataList = responseData['data'];
        return dataList.map((item) {
          return DropdownMenuItem<int>(
            value: item['value'], // Adjust based on API response
            child: Text(item['label']),
          );
        }).toList();
      } else {
        throw Exception('Failed to fetch areas: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load areas');
    }
  }

  Future<void> _fetchSupplierCategories() async {
    try {
      await _supplierCategoryService.fetchSupplierCategories(
          isInitialLoad: true);
      setState(() {
        supplierCategories = _supplierCategoryService.supplierCategories;
      });
    } catch (e) {
      throw Exception("Error fetching categories: $e");
    }
  }

  void _showFilterBottomSheet(BuildContext context) {
    showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        builder: (context) {
          return CustomFilterBottomSheet(
            title: 'Filter',
            dropdownConfigs: [
              DropdownConfig(
                id: 'kategori',
                hint: 'Select kategori',
                selectedValue: _selectedCategoryId,
                fetchDropdownItems: () => _fetchCategoriesOptions(
                    '${dotenv.env['API_URL']}/kategori-pemasok/option'),
                onChanged: (value) {
                  setState(() {
                    _selectedCategoryId = value;
                  });
                },
              )
            ],
            useDateFilter: false,
          );
        });
  }

  void _navigateToForm(
    Supplier? currentSupplier,
  ) {
    final TextEditingController nameController =
        TextEditingController(text: currentSupplier?.name);
    final TextEditingController addressontroller =
        TextEditingController(text: currentSupplier?.address ?? '');
    final TextEditingController cityController =
        TextEditingController(text: currentSupplier?.city);

    final TextEditingController provinceController =
        TextEditingController(text: currentSupplier?.province);
    final TextEditingController stateController =
        TextEditingController(text: currentSupplier?.state);
    final TextEditingController contactNameController =
        TextEditingController(text: currentSupplier?.contactName);
    final TextEditingController emailController =
        TextEditingController(text: currentSupplier?.email);

    final TextEditingController phoneController = TextEditingController(
        text: currentSupplier?.phone != null
            ? currentSupplier!.phone.toString()
            : '');

    final TextEditingController postCodeController = TextEditingController(
        text: currentSupplier?.postCode != null
            ? currentSupplier!.postCode.toString()
            : '');

    SupplierCategory? selectedSupplierCategory = currentSupplier != null
        ? supplierCategories.firstWhere(
            (category) => category.name == currentSupplier.category,
            orElse: () => supplierCategories.first,
          )
        : null;

    final fields = [
      FormFieldData(
          label: 'Kategori',
          controller:
              TextEditingController(text: selectedSupplierCategory?.name ?? ''),
          hint: 'Pilih kategori',
          options: supplierCategories
              .map((category) => category.name)
              .where((name) => name != null)
              .cast<String>()
              .toList(),
          fieldType: FieldType.dropdown,
          isRequired: true,
          selectedValue: selectedSupplierCategory?.name,
          selectedId: selectedSupplierCategory?.id),
      FormFieldData(
          label: 'Nama',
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
          label: 'Kota',
          controller: cityController,
          hint: '',
          fieldType: FieldType.text,
          isRequired: false),
      FormFieldData(
          label: 'Provinsi',
          controller: provinceController,
          hint: '',
          fieldType: FieldType.text,
          isRequired: false),
      FormFieldData(
          label: 'Negara',
          controller: stateController,
          hint: '',
          fieldType: FieldType.text,
          isRequired: false),
      FormFieldData(
          label: 'Kode Pos',
          controller: postCodeController,
          hint: '',
          fieldType: FieldType.text,
          isRequired: false),
      FormFieldData(
          label: 'Kode Pos',
          controller: postCodeController,
          hint: '',
          fieldType: FieldType.text,
          isRequired: false),
      FormFieldData(
          label: 'Nama Kontak',
          controller: contactNameController,
          hint: '',
          fieldType: FieldType.text,
          isRequired: true),
      FormFieldData(
          label: 'Telp',
          controller: phoneController,
          hint: '',
          fieldType: FieldType.text,
          isRequired: true),
      FormFieldData(
          label: 'Email',
          controller: emailController,
          hint: '',
          fieldType: FieldType.text,
          isRequired: true),
    ];

    final isSubmitting = ValueNotifier<bool>(false);

    Navigator.push(
        context,
        MaterialPageRoute(
            builder: (context) => DynamicFormScreen(
                  fields: fields,
                  title: currentSupplier == null
                      ? 'Tambah Pemasok'
                      : 'Edit Pemasok',
                  submitLabel: 'Submit',
                  isLoading: isSubmitting.value,
                  isAllowed: _canUpdate,
                  onSubmit: () async {
                    if (isSubmitting.value) return;
                    bool isValid = fields.every(
                        (field) => field.controller.text.trim().isNotEmpty);

                    if (isValid) {
                      final int? selectedSupplierCategoryId = supplierCategories
                          .firstWhere((category) =>
                              category.name ==
                              fields
                                  .firstWhere(
                                      (field) => field.label == 'Kategori')
                                  .selectedValue)
                          .id;

                      final supplierName = nameController.text.trim();
                      final supplierCity = cityController.text.trim();
                      final supplierAddress = addressontroller.text.trim();
                      final supplierCategory = fields
                              .firstWhere((field) => field.label == 'Kategori')
                              .selectedValue ??
                          '';

                      final supplierProvince = provinceController.text.trim();
                      final supplierState = stateController.text.trim();
                      final supplierContactName =
                          contactNameController.text.trim();

                      final supplierPhone = phoneController.text.trim();
                      final supplierPostCode = postCodeController.text.trim();
                      final supplierEmail = emailController.text.trim();

                      final newSupplier = Supplier(
                        name: supplierName,
                        city: supplierCity,
                        address: supplierAddress,
                        categoryId: selectedSupplierCategoryId,
                        category: supplierCategory,
                        province: supplierProvince,
                        state: supplierState,
                        postCode: int.parse(supplierPostCode),
                        phone: int.parse(supplierPhone),
                        email: supplierEmail,
                        contactName: supplierContactName,
                      );
                      try {
                        isSubmitting.value = true;
                        String? responseMessage;

                        if (currentSupplier != null) {
                          await _supplierService.updateSupplier(
                              currentSupplier.id, newSupplier, isSubmitting);
                        } else {
                          await _supplierService.addSupplier(
                              newSupplier, isSubmitting);
                        }
                        if (context.mounted) {
                          Navigator.pop(context);

                          showResultDialog(
                              context: context,
                              success: true,
                              actionType:
                                  currentSupplier != null ? 'edit' : 'add',
                              customMessage: responseMessage);
                        }
                      } catch (error) {
                        if (context.mounted) {
                          showResultDialog(
                              context: context,
                              success: false,
                              actionType:
                                  currentSupplier != null ? 'edit' : 'add',
                              customMessage: error.toString());
                        }
                      } finally {
                        isSubmitting.value = false;
                      }
                    } else {
                      showResultDialog(
                        context: context,
                        success: false,
                        actionType: currentSupplier != null ? 'edit' : 'add',
                      );
                    }
                  },
                  onDelete: currentSupplier != null
                      ? () => showDeleteConfirmationDialog(
                            title: 'Delete',
                            message: 'Anda yakin ingin menghapus data ini?',
                            context: context,
                            isLoading: isSubmitting.value,
                            onConfirm: () async {
                              if (isSubmitting.value) return;

                              try {
                                isSubmitting.value = false;
                                String? responseMessage;

                                await _supplierService.deleteSupplier(
                                    currentSupplier.id, isSubmitting);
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
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Pemasok',
        onBack: () {
          Navigator.pop(context);
        },
      ),
      body: Container(
          color: const Color(0xFFEBEBEB),
          child: Column(
            children: [
              Padding(
                  padding: const EdgeInsets.all(8),
                  child: Stack(
                    alignment: Alignment.centerRight,
                    children: [
                      TextField(
                        decoration: InputDecoration(
                            hintText: 'Search',
                            prefixIcon: const Icon(Icons.search),
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none),
                            filled: true,
                            fillColor: Colors.white),
                        onChanged: _onSearchChanged,
                      ),
                      Positioned(
                          right: 8,
                          child: InkWell(
                            onTap: () {
                              _showFilterBottomSheet(context);
                            },
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              child: const Icon(
                                Icons.filter_list,
                                color: Colors.black,
                              ),
                            ),
                          )),
                    ],
                  )),
              Expanded(
                  child: SupplierListWidget(
                apiUrl: _supplierService.baseUrl,
                onSupplierTap: _navigateToForm,
                searchQuery: _searchQuery,
                canUpdate: _canUpdate,
                categoryId: _selectedCategoryId,
              ))
            ],
          )),
      floatingActionButton: _canCreate
          ? CustomFloatingActionButton(
              onPressed: () => _navigateToForm(null),
              icon: const Icon(
                Icons.add,
                color: Colors.white,
              ),
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}

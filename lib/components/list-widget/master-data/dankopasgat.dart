import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/button/custom_floating_action_button.dart';
import 'package:panen_uang_app/components/card/custom_card.dart';
import 'package:panen_uang_app/components/custom_description.dart';
import 'package:panen_uang_app/components/form/dynamic_form_screen.dart';
import 'package:panen_uang_app/helpers/show_delete_confirmation.dart';
import 'package:panen_uang_app/helpers/show_result_dialog.dart';
import 'package:panen_uang_app/models/master-data/area_category.dart';
import 'package:panen_uang_app/models/master-data/bank_category.dart';
import 'package:panen_uang_app/models/master-data/dankopasgat.dart';
import 'package:provider/provider.dart';

class DankopasgatListWidget extends StatefulWidget {
  final String apiUrl;
  final String searchQuery;
  final int? areaId;
  final bool? canUpdate;
  final bool? canCreate;

  const DankopasgatListWidget(
      {super.key,
      required this.apiUrl,
      required this.searchQuery,
      this.areaId,
      this.canUpdate,
      this.canCreate});

  @override
  State<DankopasgatListWidget> createState() => _DankopasgatListWidgetState();
}

class _DankopasgatListWidgetState extends State<DankopasgatListWidget> {
  late DankopasgatService _dankopasgatService;
  final ScrollController _scrollController = ScrollController();
  final AreaCategoryService _areaCategoryService = AreaCategoryService();
  final BankCategoryService _bankCategoryService = BankCategoryService();

  List<AreaCategory> areaCategories = [];
  List<BankCategory> bankCategories = [];

  @override
  void initState() {
    super.initState();
    _dankopasgatService = DankopasgatService();
    _dankopasgatService.fetchDankopasgats(isInitialLoad: true);
    _fetchAreaCategories();
    _fetchBankCategories();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent - 100 &&
          !_dankopasgatService.isLoading &&
          _dankopasgatService.hasMoreData) {
        _dankopasgatService.fetchDankopasgats();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(DankopasgatListWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.searchQuery != widget.searchQuery ||
        oldWidget.areaId != widget.areaId) {
      _dankopasgatService.fetchDankopasgats(
          isInitialLoad: true,
          searchQuery: widget.searchQuery,
          areaId: widget.areaId);
    }
  }

  Future<void> _fetchAreaCategories() async {
    try {
      await _areaCategoryService.fetchAreaCategories(isInitialLoad: true);
      setState(() {
        areaCategories = _areaCategoryService.areaCategories;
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

  void _navigateToForm(Dankopasgat? currentDankopasgat) {
    final TextEditingController nameController =
        TextEditingController(text: currentDankopasgat?.name ?? '');
    final TextEditingController addressController =
        TextEditingController(text: currentDankopasgat?.address ?? '');
    final TextEditingController phoneController = TextEditingController(
        text: currentDankopasgat?.phoneNumber != null
            ? currentDankopasgat!.phoneNumber.toString()
            : '');
    final TextEditingController accountController = TextEditingController(
        text: currentDankopasgat?.accountNumber != null
            ? currentDankopasgat!.accountNumber.toString()
            : '');
    final TextEditingController accountNameController =
        TextEditingController(text: currentDankopasgat?.accountName ?? '');

    AreaCategory? selectedAreaCategory = currentDankopasgat != null
        ? areaCategories.firstWhere(
            (category) => category.label == currentDankopasgat.area,
            orElse: () => areaCategories.first)
        : null;
    BankCategory? selectedBankCategory = currentDankopasgat != null
        ? bankCategories.firstWhere(
            (category) => category.label == currentDankopasgat.bank,
            orElse: () => bankCategories.first)
        : null;

    final fields = [
      FormFieldData(
          label: 'Nama DanKoPasgat',
          controller: nameController,
          hint: '',
          fieldType: FieldType.text,
          isRequired: true),
      FormFieldData(
        label: 'Wilayah',
        controller:
            TextEditingController(text: selectedAreaCategory?.label ?? ''),
        hint: 'Pilih Wilayah',
        options: areaCategories
            .map((category) => category.label)
            .where((label) => label != null)
            .cast<String>()
            .toList(),
        fieldType: FieldType.dropdown,
        isRequired: true,
        selectedValue: selectedAreaCategory?.label,
        selectedId: selectedAreaCategory?.value,
      ),
      FormFieldData(
          label: 'Alamat',
          controller: addressController,
          hint: '',
          fieldType: FieldType.text,
          isRequired: false),
      FormFieldData(
          label: 'No. Whatsapp',
          controller: phoneController,
          hint: '',
          fieldType: FieldType.text,
          isRequired: false),
      FormFieldData(
          label: 'Bank',
          controller:
              TextEditingController(text: selectedBankCategory?.label ?? ''),
          options: bankCategories
              .map((category) => category.label)
              .where((label) => label != null)
              .cast<String>()
              .toList(),
          hint: 'Pilih bank',
          fieldType: FieldType.dropdown,
          isRequired: false,
          selectedValue: selectedBankCategory?.label,
          selectedId: selectedBankCategory?.value),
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
                  title: currentDankopasgat == null
                      ? 'Tambah DanKoPasgat'
                      : 'Edit DanKoPasgat',
                  submitLabel: currentDankopasgat != null ? 'Save' : 'Submit',
                  isLoading: isSubmitting.value,
                  isAllowed: widget.canUpdate!,
                  onSubmit: () async {
                    if (isSubmitting.value) return;

                    bool isValid = fields.every(
                        (field) => field.controller.text.trim().isNotEmpty);

                    if (isValid) {
                      final int? selectedBankId = bankCategories
                          .firstWhere((category) =>
                              category.label ==
                              fields
                                  .firstWhere((field) => field.label == 'Bank')
                                  .selectedValue)
                          .value;
                      final bank = fields
                              .firstWhere((field) => field.label == 'Bank')
                              .selectedValue ??
                          '';
                      final int? selectedAreaId = areaCategories
                          .firstWhere((category) =>
                              category.label ==
                              fields
                                  .firstWhere(
                                      (field) => field.label == 'Wilayah')
                                  .selectedValue)
                          .value;

                      final area = fields
                              .firstWhere((field) => field.label == 'Wilayah')
                              .selectedValue ??
                          '';
                      final dankopasgatName = nameController.text.trim();
                      final dankopasgatAddress = addressController.text.trim();
                      final dankopasgatPhoneNumber =
                          phoneController.text.trim();
                      final dankopasgatBank = bank;
                      final dankopasgatArea = area;
                      final dankopasgatAccount = accountController.text.trim();
                      final dankopasgatAccountName =
                          accountNameController.text.trim();

                      final newDankopasgat = Dankopasgat(
                          name: dankopasgatName,
                          areaId: selectedAreaId,
                          area: dankopasgatArea,
                          bankId: selectedBankId,
                          bank: dankopasgatBank,
                          address: dankopasgatAddress,
                          phoneNumber: int.parse(dankopasgatPhoneNumber),
                          accountName: dankopasgatAccountName,
                          accountNumber: int.parse(dankopasgatAccount));
                      try {
                        isSubmitting.value = true;
                        String? responseMessage;

                        if (currentDankopasgat != null) {
                          await _dankopasgatService.updateDankopasgat(
                              currentDankopasgat.id,
                              newDankopasgat,
                              isSubmitting);
                        } else {
                          await _dankopasgatService.addDankopasgat(
                              newDankopasgat, isSubmitting);
                        }
                        if (context.mounted) {
                          Navigator.pop(context);
                          showResultDialog(
                              context: context,
                              success: true,
                              actionType:
                                  currentDankopasgat != null ? 'edit' : 'add',
                              customMessage: responseMessage);
                        }
                      } catch (error) {
                        if (context.mounted) {
                          showResultDialog(
                              context: context,
                              success: false,
                              actionType:
                                  currentDankopasgat != null ? 'edit' : 'add',
                              customMessage: error.toString());
                        }
                      } finally {
                        isSubmitting.value = false;
                      }
                    } else {
                      showResultDialog(
                        context: context,
                        success: false,
                        actionType: currentDankopasgat != null ? 'edit' : 'add',
                      );
                    }
                  },
                  onDelete: currentDankopasgat != null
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

                                await _dankopasgatService.deleteDankopasgat(
                                    currentDankopasgat.id!, isSubmitting);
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
        ChangeNotifierProvider<DankopasgatService>(
          create: (_) => _dankopasgatService,
          child: Consumer<DankopasgatService>(
            builder: (context, dankopasgatService, _) {
              if (dankopasgatService.isLoading &&
                  dankopasgatService.dankopasgats.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }
              if (dankopasgatService.dankopasgats.isEmpty) {
                return const Center(
                  child: CustomDescription(text: 'No Data'),
                );
              }

              return RefreshIndicator(
                  onRefresh: dankopasgatService.refetchDankopasgats,
                  child: ListView.builder(
                    // shrinkWrap: true,
                    // physics: const NeverScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(8),
                    controller: _scrollController,
                    itemCount: dankopasgatService.dankopasgats.length +
                        (dankopasgatService.hasMoreData ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index < dankopasgatService.dankopasgats.length) {
                        final dankopasgat =
                            dankopasgatService.dankopasgats[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: GestureDetector(
                            onTap: () => _navigateToForm(dankopasgat),
                            child: CustomCard(
                                canUpdate: widget.canUpdate,
                                child: ListTile(
                                  title: Text(dankopasgat.name ?? '-'),
                                  subtitle: Text(dankopasgat.area ?? '- '),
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

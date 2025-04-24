import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/button/custom_floating_action_button.dart';
import 'package:panen_uang_app/components/card/custom_card.dart';
import 'package:panen_uang_app/components/custom_description.dart';
import 'package:panen_uang_app/components/form/dynamic_form_bottom_sheet.dart';
import 'package:panen_uang_app/helpers/show_delete_confirmation.dart';
import 'package:panen_uang_app/helpers/show_form_bottom_sheet.dart';
import 'package:panen_uang_app/helpers/show_result_dialog.dart';
import 'package:panen_uang_app/models/persediaan/unit.dart';
import 'package:provider/provider.dart';

class UnitListWidget extends StatefulWidget {
  final String apiUrl;
  final String searchQuery;
  final bool? canUpdate;
  final bool? canCreate;

  const UnitListWidget(
      {super.key,
      required this.apiUrl,
      required this.searchQuery,
      this.canUpdate,
      this.canCreate});

  @override
  State<UnitListWidget> createState() => _UnitListWidgetState();
}

class _UnitListWidgetState extends State<UnitListWidget> {
  late UnitService _unitService;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _unitService = UnitService();
    _unitService.fetchUnits(isInitialLoad: true);

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent - 100 &&
          !_unitService.isLoading &&
          _unitService.hasMoreData) {
        _unitService.fetchUnits();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(UnitListWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.searchQuery != widget.searchQuery) {
      _unitService.fetchUnits(
          isInitialLoad: true, searchQuery: widget.searchQuery);
    }
  }

  void _showUnitForm(Unit? currentUnit) {
    final TextEditingController nameController =
        TextEditingController(text: currentUnit?.name);

    final fields = [
      FormFieldData(
          label: 'Nama Satuan',
          controller: nameController,
          hint: '',
          fieldType: FieldType.text,
          isRequired: true),
    ];

    final isSubmitting = ValueNotifier<bool>(false);

    showFormBottomSheet(
      context: context,
      fields: fields,
      title: currentUnit != null ? 'Edit Satuan' : 'Tambah Satuan',
      submitLabel: currentUnit != null ? 'Save' : 'Submit',
      isLoading: isSubmitting.value,
      isAllowed: widget.canUpdate!,
      onSubmit: () async {
        if (isSubmitting.value) return;

        bool isValid =
            fields.every((field) => field.controller.text.trim().isNotEmpty);

        if (isValid) {
          final unitName = nameController.text.trim();
          final newUnit = Unit(name: unitName);

          try {
            isSubmitting.value = true;
            String? responseMessage;

            if (currentUnit != null) {
              await _unitService.updateUnit(
                  currentUnit.id, newUnit, isSubmitting);
            } else {
              await _unitService.addUnit(newUnit, isSubmitting);
            }
            if (mounted) {
              Navigator.pop(context); // Close the bottom sheet
              showResultDialog(
                  context: context,
                  success: true,
                  actionType: currentUnit != null ? 'edit' : 'add',
                  customMessage: responseMessage);
            }
          } catch (error) {
            if (mounted) {
              showResultDialog(
                  context: context,
                  success: true,
                  actionType: currentUnit != null ? 'edit' : 'add',
                  customMessage: error.toString());
            }
          } finally {
            isSubmitting.value = false;
          }
        } else {
          showResultDialog(
            context: context,
            success: false,
            actionType: currentUnit != null ? 'edit' : 'add',
          );
        }
      },
      onDelete: currentUnit != null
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

                    await _unitService.deleteUnit(
                        currentUnit.id!, isSubmitting);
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
        ChangeNotifierProvider<UnitService>(
          create: (_) => _unitService,
          child: Consumer<UnitService>(
            builder: (context, unitService, _) {
              if (unitService.isLoading && unitService.units.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }
              if (unitService.units.isEmpty) {
                return const Center(
                  child: CustomDescription(text: 'No Data'),
                );
              }

              return RefreshIndicator(
                  onRefresh: unitService.refetchUnits,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(8),
                    controller: _scrollController,
                    itemCount: unitService.units.length +
                        (unitService.hasMoreData ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index < unitService.units.length) {
                        final unit = unitService.units[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: GestureDetector(
                            onTap: () => _showUnitForm(unit),
                            child: CustomCard(
                                canUpdate: widget.canUpdate,
                                child: ListTile(
                                  title: Text(unit.name ?? '-'),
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
                onPressed: () => _showUnitForm(null),
                icon: const Icon(
                  Icons.add,
                  color: Colors.white,
                ),
              ))
      ],
    );
  }
}

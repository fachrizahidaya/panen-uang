import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/button/custom_floating_action_button.dart';
import 'package:panen_uang_app/components/card/custom_card.dart';
import 'package:panen_uang_app/components/custom_description.dart';
import 'package:panen_uang_app/components/form/dynamic_form_bottom_sheet.dart';
import 'package:panen_uang_app/helpers/show_delete_confirmation.dart';
import 'package:panen_uang_app/helpers/show_form_bottom_sheet.dart';
import 'package:panen_uang_app/helpers/show_result_dialog.dart';
import 'package:panen_uang_app/models/master-data/area.dart';
import 'package:provider/provider.dart';

class AreaListWidget extends StatefulWidget {
  final String apiUrl;
  final String searchQuery;
  final bool? canUpdate;
  final bool? canCreate;

  const AreaListWidget({
    super.key,
    required this.apiUrl,
    required this.searchQuery,
    this.canUpdate,
    this.canCreate,
  });

  @override
  State<AreaListWidget> createState() => _AreaListWidgetState();
}

class _AreaListWidgetState extends State<AreaListWidget> {
  late AreaService _areaService;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _areaService = AreaService();
    _areaService.fetchAreas(isInitialLoad: true);

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent - 100 &&
          !_areaService.isLoading &&
          _areaService.hasMoreData) {
        // Trigger lazy loading when reaching near the bottom of the list
        _areaService.fetchAreas();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(AreaListWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.searchQuery != widget.searchQuery) {
      _areaService.fetchAreas(
          isInitialLoad: true, searchQuery: widget.searchQuery);
    }
  }

  void _showAreaForm(Area? currentArea) {
    final TextEditingController nameController =
        TextEditingController(text: currentArea?.name);

    final isFormValid =
        ValueNotifier<bool>(nameController.text.trim().isNotEmpty);

    final fields = [
      FormFieldData(
        label: 'Nama Wilayah',
        controller: nameController,
        hint: '',
        fieldType: FieldType.text,
        isRequired: true,
      ),
    ];

    final isSubmitting = ValueNotifier<bool>(false);

    nameController.addListener(() {
      final isValid = nameController.text.trim().isNotEmpty;
      if (isValid != isFormValid.value) {
        isFormValid.value = isValid;
      }
    });

    showFormBottomSheet(
        context: context,
        fields: fields,
        title: currentArea != null ? 'Edit Wilayah' : 'Tambah Wilayah',
        submitLabel: currentArea != null ? 'Save' : 'Submit',
        isLoading: isSubmitting.value,
        isAllowed: widget.canUpdate!,
        onSubmit: () async {
          if (isSubmitting.value) return;

          bool isValid =
              fields.every((field) => field.controller.text.trim().isNotEmpty);

          if (isValid) {
            final areaName = nameController.text.trim();
            final newArea = Area(name: areaName);

            try {
              isSubmitting.value = true;

              String? responseMessage;

              if (currentArea != null) {
                await _areaService.updateArea(
                    currentArea.id, newArea, isSubmitting);
              } else {
                await _areaService.addArea(newArea, isSubmitting);
              }

              if (mounted) {
                Navigator.pop(context);
                setState(() {
                  _areaService.fetchAreas(isInitialLoad: true);
                });
                showResultDialog(
                    context: context,
                    success: true,
                    actionType: currentArea != null ? 'edit' : 'add',
                    customMessage: responseMessage);
              }
            } catch (error) {
              if (mounted) {
                showResultDialog(
                    context: context,
                    success: false,
                    actionType: currentArea != null ? 'edit' : 'add',
                    customMessage: error.toString());
              }
            } finally {
              isSubmitting.value = false;
            }
          } else {
            showResultDialog(
                context: context,
                success: false,
                actionType: currentArea != null ? 'edit' : 'add');
          }
        },
        onDelete: currentArea != null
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

                        await _areaService.deleteArea(
                            currentArea.id!, isSubmitting);

                        // _areaService.fetchAreas(isInitialLoad: true);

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
    return Stack(
      children: [
        ChangeNotifierProvider<AreaService>(
          create: (_) => _areaService,
          child: Consumer<AreaService>(
            builder: (context, areaService, _) {
              if (areaService.isLoading && areaService.areas.isEmpty) {
                // Show loading indicator while initially loading data
                return const Center(child: CircularProgressIndicator());
              }

              if (areaService.areas.isEmpty) {
                return const Center(
                  child: CustomDescription(text: 'No Data'),
                );
              }

              return RefreshIndicator(
                  onRefresh: areaService.refetchAreas, // Pull-to-refresh
                  child: ListView.builder(
                    // shrinkWrap: true,
                    // physics: const NeverScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(8),
                    controller: _scrollController,
                    itemCount: areaService.areas.length +
                        (areaService.hasMoreData ? 1 : 0), // +1 for lazy load
                    itemBuilder: (context, index) {
                      if (index < areaService.areas.length) {
                        // Render area item
                        final area = areaService.areas[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: GestureDetector(
                            onTap: () => _showAreaForm(area),
                            child: CustomCard(
                                canUpdate: widget.canUpdate,
                                child: ListTile(
                                  title: Text(area.name ?? '-'),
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
        ),
        if (widget.canCreate!)
          Positioned(
              bottom: 16,
              right: 16,
              child: CustomFloatingActionButton(
                onPressed: () => _showAreaForm(null),
                icon: const Icon(
                  Icons.add,
                  color: Colors.white,
                ),
              ))
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/button/custom_floating_action_button.dart';
import 'package:panen_uang_app/components/card/custom_card.dart';
import 'package:panen_uang_app/components/custom_description.dart';
import 'package:panen_uang_app/components/form/dynamic_form_bottom_sheet.dart';
import 'package:panen_uang_app/helpers/show_delete_confirmation.dart';
import 'package:panen_uang_app/helpers/show_form_bottom_sheet.dart';
import 'package:panen_uang_app/helpers/show_result_dialog.dart';
import 'package:panen_uang_app/models/master-data/courier.dart';
import 'package:provider/provider.dart';

class CourierListWidget extends StatefulWidget {
  final String apiUrl;
  final String searchQuery;
  final bool? canUpdate;
  final bool? canCreate;

  const CourierListWidget(
      {super.key,
      required this.apiUrl,
      required this.searchQuery,
      this.canUpdate,
      this.canCreate});

  @override
  State<CourierListWidget> createState() => _CourierListWidgetState();
}

class _CourierListWidgetState extends State<CourierListWidget> {
  late CourierService _courierService;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _courierService = CourierService();
    _courierService.fetchCouriers(isInitialLoad: true);

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent - 100 &&
          !_courierService.isLoading &&
          _courierService.hasMoreData) {
        _courierService.fetchCouriers();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(CourierListWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.searchQuery != widget.searchQuery) {
      _courierService.fetchCouriers(
          isInitialLoad: true, searchQuery: widget.searchQuery);
    }
  }

  void _showCourierForm(Courier? currentCourier) {
    final TextEditingController nameController =
        TextEditingController(text: currentCourier?.name);

    final fields = [
      FormFieldData(
          label: 'Nama Kurir',
          controller: nameController,
          hint: '',
          fieldType: FieldType.text,
          isRequired: true),
    ];

    final isSubmitting = ValueNotifier<bool>(false);

    showFormBottomSheet(
        context: context,
        fields: fields,
        title: currentCourier != null ? 'Edit Kurir' : 'Tambah Kurir',
        submitLabel: currentCourier != null ? 'Save' : 'Submit',
        isLoading: isSubmitting.value,
        isAllowed: widget.canUpdate!,
        onSubmit: () async {
          if (isSubmitting.value) return;

          bool isValid =
              fields.every((field) => field.controller.text.trim().isNotEmpty);

          if (isValid) {
            final courierName = nameController.text.trim();
            final newCourier = Courier(name: courierName);

            try {
              isSubmitting.value = true;
              String? responseMessage;

              if (currentCourier != null) {
                await _courierService.updateCourier(
                    currentCourier.id, newCourier, isSubmitting);
              } else {
                await _courierService.addCourier(newCourier, isSubmitting);
              }
              if (mounted) {
                Navigator.pop(context);
                showResultDialog(
                    context: context,
                    success: true,
                    actionType: currentCourier != null ? 'edit' : 'add',
                    customMessage: responseMessage);
              }
            } catch (error) {
              if (mounted) {
                showResultDialog(
                    context: context,
                    success: false,
                    actionType: 'add',
                    customMessage: error.toString());
              }
            } finally {
              isSubmitting.value = false;
            }
          } else {
            showResultDialog(
              context: context,
              success: false,
              actionType: currentCourier != null ? 'edit' : 'add',
            );
          }
        },
        onDelete: currentCourier != null
            ? () async => {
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

                          await _courierService.deleteCourier(
                              currentCourier.id!, isSubmitting);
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
                      })
                }
            : null);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ChangeNotifierProvider<CourierService>(
          create: (_) => _courierService,
          child: Consumer<CourierService>(
            builder: (context, courierService, _) {
              if (courierService.isLoading && courierService.couriers.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }

              if (courierService.couriers.isEmpty) {
                return const Center(
                  child: CustomDescription(text: 'No Data'),
                );
              }

              return RefreshIndicator(
                  onRefresh: courierService.refetchCouriers,
                  child: ListView.builder(
                    // shrinkWrap: true,
                    // physics: const NeverScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(8),
                    controller: _scrollController,
                    itemCount: courierService.couriers.length +
                        (courierService.hasMoreData ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index < courierService.couriers.length) {
                        final courier = courierService.couriers[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: GestureDetector(
                            onTap: () => _showCourierForm(courier),
                            child: CustomCard(
                                canUpdate: widget.canUpdate,
                                child: ListTile(
                                  title: Text(courier.name ?? '-'),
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
                onPressed: () => _showCourierForm(null),
                icon: const Icon(
                  Icons.add,
                  color: Colors.white,
                ),
              ))
      ],
    );
  }
}

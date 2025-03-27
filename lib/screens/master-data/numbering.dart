import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/layout/top/custom_app_bar.dart';
import 'package:panen_uang_app/components/button/custom_floating_action_button.dart';
import 'package:panen_uang_app/components/form/dynamic_form_bottom_sheet.dart';
import 'package:panen_uang_app/components/list-widget/master-data/numbering.dart';
import 'package:panen_uang_app/helpers/auth/role_check.dart';
import 'package:panen_uang_app/helpers/show_form_bottom_sheet.dart';
import 'package:panen_uang_app/helpers/show_result_dialog.dart';
import 'package:panen_uang_app/models/master-data/numbering.dart';

class NumberingScreen extends StatefulWidget {
  const NumberingScreen({super.key});

  @override
  State<NumberingScreen> createState() => _NumberingScreenState();
}

class _NumberingScreenState extends State<NumberingScreen> {
  final NumberingService _numberingService = NumberingService();
  String _searchQuery = '';
  final RoleService _roleService = RoleService();
  final RoleCheck _roleCheck = RoleCheck();

  bool _canCreate = false;
  bool _canUpdate = false;

  @override
  void initState() {
    super.initState();
    _numberingService.fetchNumbering(isInitialLoad: true);
    _initializeRoles();
  }

  Future<void> _initializeRoles() async {
    try {
      await _roleService.fetchRole();
      await _roleCheck.loadRoles();

      setState(() {
        _canCreate = _roleCheck.checkRole("Penomoran", "create");
        _canUpdate = _roleCheck.checkRole("Penomoran", "update");
      });
    } catch (e) {
      throw Exception('Error initializing roles: $e');
    }
  }

  void _onSearchChanged(String value) {
    setState(() {
      _searchQuery = value;
    });
    _numberingService.fetchNumbering(
        isInitialLoad: true, searchQuery: _searchQuery);
  }

  void _showNumberingForm(Numbering? currentNumbering) {
    final TextEditingController nameController =
        TextEditingController(text: currentNumbering?.name);

    final fields = [
      FormFieldData(
          label: 'Nama Penomoran',
          controller: nameController,
          hint: '',
          fieldType: FieldType.text,
          isRequired: true),
    ];

    final isSubmitting = ValueNotifier<bool>(false);

    showFormBottomSheet(
      context: context,
      fields: fields,
      title: currentNumbering != null ? 'Edit Penomoran' : 'Tambah Penomoran',
      submitLabel: currentNumbering != null ? 'Save' : 'Submit',
      isLoading: isSubmitting.value,
      onSubmit: () async {
        if (isSubmitting.value) return;

        bool isValid =
            fields.every((field) => field.controller.text.trim().isNotEmpty);

        if (isValid) {
          final numberingkName = nameController.text.trim();
          final newNumbering = Numbering(name: numberingkName);

          try {
            isSubmitting.value = true;
            String? responseMessage;

            if (currentNumbering != null) {
              await _numberingService.updateNumbering(
                  currentNumbering.id, newNumbering, isSubmitting);
            }

            if (mounted) {
              Navigator.pop(context);
              showResultDialog(
                  context: context,
                  success: true,
                  actionType: currentNumbering != null ? 'edit' : 'add',
                  customMessage: responseMessage);
            }
          } catch (error) {
            if (mounted) {
              showResultDialog(
                  context: context,
                  success: false,
                  actionType: currentNumbering != null ? 'edit' : 'add',
                  customMessage: error.toString());
            }
          } finally {
            isSubmitting.value = false;
          }
        } else {
          showResultDialog(
              context: context,
              success: false,
              actionType: currentNumbering != null ? 'edit' : 'add');
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Penomoran',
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
              child: TextField(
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
            ),
            Expanded(
                child: NumberingListWidget(
              apiUrl: _numberingService.baseUrl,
              onNumberingTap: _showNumberingForm,
              searchQuery: _searchQuery,
              canUpdate: _canUpdate,
            ))
          ],
        ),
      ),
      floatingActionButton: _canCreate
          ? CustomFloatingActionButton(
              onPressed: () => _showNumberingForm(null),
              icon: const Icon(
                Icons.add,
                color: Colors.white,
              ))
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}

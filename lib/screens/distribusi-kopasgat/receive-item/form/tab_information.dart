import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:panen_uang_app/components/form/form_group.dart';
import 'package:panen_uang_app/components/form/form_group_text_multiline.dart';
import 'package:panen_uang_app/components/form/form_input_text.dart';
import 'package:panen_uang_app/components/form/form_select.dart';
import 'package:panen_uang_app/components/form/select_dialog.dart';
import 'package:panen_uang_app/components/theme.dart';
import 'package:panen_uang_app/models/master-data/kopasgat.dart';
import 'package:panen_uang_app/providers/user_provider.dart';
import 'package:provider/provider.dart';

class TabInformation extends StatefulWidget {
  // ignore: prefer_typing_uninitialized_variables
  final formData;
  // ignore: prefer_typing_uninitialized_variables
  final kopasgatOption;
  // ignore: prefer_typing_uninitialized_variables
  final onHandleChangeInput;

  const TabInformation(
      {super.key,
      this.formData,
      this.onHandleChangeInput,
      this.kopasgatOption});

  @override
  State<TabInformation> createState() => _TabInformationState();
}

class _TabInformationState extends State<TabInformation> {
  final KopasgatService _kopasgatService = KopasgatService();

  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _kopasgatController = TextEditingController();

  late String kopasgatName = '';
  late List<dynamic> itemOption = [];

  Future<void> _getDataKopasgat(kopasgatId) async {
    final authUser = Provider.of<UserProvider>(context, listen: false).user;

    await Provider.of<KopasgatService>(context, listen: false)
        .getDataView(authUser?.referenceId.toString()
            // kopasgatId.toString()
            );

    final result =
        // ignore: use_build_context_synchronously
        Provider.of<KopasgatService>(context, listen: false).dataView;

    setState(() {
      widget.formData['alamat_pengiriman'] = result[0]['alamat'];
      widget.formData['nama_kopasgat'] = result[0]['nama'];
      widget.formData['kopasgat_id'] = result[0]['id'].toString();
      _addressController.text = result[0]['alamat'];
      _kopasgatController.text = result[0]['nama'];
      kopasgatName = result[0]['nama'];
    });
  }

  Future<void> _fetchItemOption() async {
    try {
      await _kopasgatService.fetchOption(isInitialLoad: true);
      setState(() {
        itemOption = _kopasgatService.listOption;
      });
    } catch (e) {
      throw Exception("Error fetching barang option: $e");
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchItemOption();
    if (widget.formData['tanggal'] != null) {
      _dateController.text = widget.formData['tanggal'];
    }

    if (widget.formData['notes'] != null) {
      _noteController.text = widget.formData['notes'] ?? '';
    }

    if (widget.formData['alamat_pengiriman'] != null) {
      _addressController.text = widget.formData['alamat_pengiriman'] ?? '';
    }

    if (widget.formData['kopasgat_id'] != null) {
      _kopasgatController.text = widget.formData['kopasgat_id'] ?? '';
    }

    _getDataKopasgat(widget.formData['kopasgat_id']);
  }

  @override
  void dispose() {
    // Dispose of the controller to free up resources
    _dateController.dispose();
    _noteController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  _selectItem() {
    showModalBottomSheet(
      context: context,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(16),
        ),
      ),
      backgroundColor: Colors.white,
      isScrollControlled: true,
      builder: (BuildContext context) {
        return SelectDialog(
            label: 'Kopasgat',
            options: itemOption,
            selected: widget.formData['kopasgat_id'].toString(),
            handleChangeValue: (e) {
              setState(() {
                widget.formData['kopasgat_id'] = e['value'].toString();
                widget.formData['nama_kopasgat'] = e['label'].toString();
              });
              _getDataKopasgat(e['value'].toString());
            });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Card(
        child: Container(
          padding: CustomTheme().padding('card'),
          child: Column(
            children: [
              FormGroup(
                label: 'Tanggal',
                formControl: TextFormField(
                  controller: _dateController,
                  style: const TextStyle(
                    fontSize: 16,
                  ),
                  decoration: CustomTheme().inputDateDecoration(),
                  keyboardType: TextInputType.datetime,
                  readOnly:
                      true, //set it true, so that user will not able to edit text
                  onTap: () async {
                    DateTime? pickedDate = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2101),
                      builder: (context, child) {
                        return Theme(
                          data: ThemeData.light().copyWith(
                            colorScheme: ColorScheme.light(
                              primary:
                                  CustomTheme().colors('base'), // <-- SEE HERE
                              onPrimary: Colors.white, // <-- SEE HERE
                              onSurface: Colors.black87, // <-- SEE HERE
                            ),
                          ),
                          child: child!,
                        );
                      },
                    );

                    if (pickedDate != null) {
                      String formattedDate =
                          DateFormat('yyyy-MM-dd').format(pickedDate);
                      setState(() {
                        _dateController.text = formattedDate;
                        widget.onHandleChangeInput('tanggal', formattedDate);
                      });
                    }
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Tanggal is required';
                    }
                    return null;
                  },
                ),
                req: true,
              ),
              CustomTheme().vGap('xl'),
              // FormSelect(
              //   label: 'Kopasgat',
              //   onTap: () => _selectItem(),
              //   selectedLabel: widget.formData['nama_kopasgat'].toString(),
              //   selectedValue: widget.formData['kopasgat_id'].toString(),
              //   required: true,
              // ),

              FormInputText(
                label: 'Kopasgat',
                fieldName: kopasgatName,
                formController: _kopasgatController,
                onChange: (value) {
                  setState(() {
                    _kopasgatController.text = value.toString();
                    widget.onHandleChangeInput('kopasgat_id', value);
                  });
                },
                disabled: true,
              ),
              CustomTheme().vGap('xl'),
              FormGroupTextMultiline(
                label: 'Alamat Pengiriman',
                formControl: TextFormField(
                  controller: _addressController,
                  style: const TextStyle(
                    fontSize: 16,
                  ),
                  decoration: CustomTheme().inputDecoration(),
                  keyboardType: TextInputType.multiline,
                  minLines: 4,
                  maxLines: 8,
                  onChanged: (value) {
                    setState(() {
                      _addressController.text = value.toString();
                      widget.onHandleChangeInput('alamat_pengiriman', value);
                    });
                  },
                ),
                req: true,
              ),
              CustomTheme().vGap('xl'),
              FormGroupTextMultiline(
                label: 'Catatan',
                formControl: TextFormField(
                  controller: _noteController,
                  style: const TextStyle(
                    fontSize: 16,
                  ),
                  decoration: CustomTheme().inputDecoration(),
                  keyboardType: TextInputType.multiline,
                  minLines: 4,
                  maxLines: 8,
                  onChanged: (value) {
                    setState(() {
                      _noteController.text = value.toString();
                      widget.onHandleChangeInput('notes', value);
                    });
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

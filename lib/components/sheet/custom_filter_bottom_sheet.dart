import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class CustomFilterBottomSheet<T> extends StatefulWidget {
  final String title;
  final List<DropdownConfig<T>>? dropdownConfigs;
  final bool useDateFilter;
  final DateTime? initialStartDate;
  final DateTime? initialEndDate;
  final ValueChanged<DateTime?>? onStartDateChanged;
  final ValueChanged<DateTime?>? onEndDateChanged;

  const CustomFilterBottomSheet({
    super.key,
    required this.title,
    this.dropdownConfigs,
    this.useDateFilter = false,
    this.initialStartDate,
    this.initialEndDate,
    this.onStartDateChanged,
    this.onEndDateChanged,
  });

  @override
  State<CustomFilterBottomSheet<T>> createState() =>
      _CustomFilterBottomSheetState<T>();
}

class _CustomFilterBottomSheetState<T>
    extends State<CustomFilterBottomSheet<T>> {
  DateTime? _startDate;
  DateTime? _endDate;
  late Map<String, T?> _selectedDropdownValues;
  late Map<String, Future<List<DropdownMenuItem<T>>>> _dropdownItems;

  @override
  void initState() {
    super.initState();
    _startDate = widget.initialStartDate;
    _endDate = widget.initialEndDate;
    _selectedDropdownValues = {
      if (widget.dropdownConfigs != null)
        for (var config in widget.dropdownConfigs!)
          config.id: config.selectedValue,
    };
    _dropdownItems = {
      if (widget.dropdownConfigs != null)
        for (var config in widget.dropdownConfigs!)
          if (config.fetchDropdownItems != null)
            config.id: config.fetchDropdownItems!(),
    };
  }

  bool get _hasSelectedValues {
    return _selectedDropdownValues.values.any((value) => value != null) ||
        _startDate != null ||
        _endDate != null;
  }

  void _clearFilters() {
    setState(() {
      _startDate = null;
      _endDate = null;
      for (var key in _selectedDropdownValues.keys) {
        _selectedDropdownValues[key] = null;
      }
    });
    widget.onStartDateChanged?.call(null);
    widget.onEndDateChanged?.call(null);
    widget.dropdownConfigs?.forEach((config) => config.onChanged(null));
  }

  Future<void> _selectDate(
      {required BuildContext context, required bool isStartDate}) async {
    DateTime? selectedDate = await showDatePicker(
        context: context,
        initialDate: isStartDate
            ? (_startDate ?? DateTime.now())
            : (_endDate ?? DateTime.now()),
        firstDate: DateTime(2000),
        lastDate: DateTime(2100));

    if (selectedDate != null) {
      setState(() {
        if (isStartDate) {
          _startDate = selectedDate;
          widget.onStartDateChanged!(_startDate);
        } else {
          _endDate = selectedDate;
          widget.onEndDateChanged!(_endDate);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Wrap(
          children: [
            Text(
              widget.title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(
              height: 16,
            ),
            if (widget.dropdownConfigs != null)
              ...widget.dropdownConfigs!.map((config) {
                if (config.hasManualItems) {
                  // Use manual items
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: DropdownButtonFormField<T>(
                      items: config.manualDropdownItems,
                      value: _selectedDropdownValues[config.id],
                      onChanged: (value) {
                        setState(() {
                          _selectedDropdownValues[config.id] = value;
                        });
                        config.onChanged(value);
                      },
                      decoration: InputDecoration(
                        labelText: config.hint,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  );
                } else if (config.fetchDropdownItems != null) {
                  // Use API-based items
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: FutureBuilder<List<DropdownMenuItem<T>>>(
                      future: _dropdownItems[config.id],
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const CircularProgressIndicator();
                        } else if (snapshot.hasError) {
                          return Text('Error: ${snapshot.error}');
                        } else if (!snapshot.hasData ||
                            snapshot.data!.isEmpty) {
                          return const Text('No options available');
                        }
                        return DropdownButtonFormField<T>(
                          items: snapshot.data,
                          value: _selectedDropdownValues[config.id],
                          onChanged: (value) {
                            setState(() {
                              _selectedDropdownValues[config.id] = value;
                            });
                            config.onChanged(value);
                          },
                          decoration: InputDecoration(
                            labelText: config.hint,
                            border: const OutlineInputBorder(),
                          ),
                        );
                      },
                    ),
                  );
                } else {
                  return const SizedBox();
                }
              }),
            const SizedBox(
              height: 16,
            ),
            if (widget.useDateFilter) ...[
              GestureDetector(
                onTap: () => _selectDate(context: context, isStartDate: true),
                child: AbsorbPointer(
                  child: TextFormField(
                    decoration: InputDecoration(
                      labelText: 'Start Date',
                      hintText: _startDate != null
                          ? DateFormat('dd-MM-yyyy').format(_startDate!)
                          : 'Select start date',
                      border: const OutlineInputBorder(),
                    ),
                    readOnly: true,
                  ),
                ),
              ),
              const SizedBox(
                height: 16,
              ),
              GestureDetector(
                onTap: () => _selectDate(context: context, isStartDate: false),
                child: AbsorbPointer(
                  child: TextFormField(
                    decoration: InputDecoration(
                      labelText: 'End Date',
                      hintText: _endDate != null
                          ? DateFormat('dd-MM-yyyy').format(_endDate!)
                          : 'Select end date',
                      border: const OutlineInputBorder(),
                    ),
                    readOnly: true,
                  ),
                ),
              ),
            ],
            const SizedBox(
              height: 16,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    child: const Text('Cancel')),
                ElevatedButton(
                    onPressed: _hasSelectedValues ? _clearFilters : null,
                    child: const Text('Clear'))
              ],
            )
          ],
        ),
      ),
    );
  }
}

class DropdownConfig<T> {
  final String id;
  final String hint;
  final Future<List<DropdownMenuItem<T>>> Function()? fetchDropdownItems;
  final List<DropdownMenuItem<T>>? manualDropdownItems;
  final T? selectedValue;
  final ValueChanged<T?> onChanged;

  DropdownConfig({
    required this.id,
    required this.hint,
    this.fetchDropdownItems,
    this.manualDropdownItems,
    this.selectedValue,
    required this.onChanged,
  });

  bool get hasManualItems =>
      manualDropdownItems != null && manualDropdownItems!.isNotEmpty;
}


import 'package:flutter/material.dart';

import 'package:ledgerly/app/theme/app_spacing.dart';
import 'package:ledgerly/core/widgets/dropdown/app_dropdown.dart';
import 'package:ledgerly/core/widgets/dropdown/app_dropdown_item.dart';
import 'package:ledgerly/core/widgets/dropdown/app_dropdown_selection_mode.dart';

class AppDropdownPreview extends StatefulWidget {
  const AppDropdownPreview({super.key});

  @override
  State<AppDropdownPreview> createState() =>
      _AppDropdownPreviewState();
}

class _AppDropdownPreviewState extends State<AppDropdownPreview> {
  final _formKey = GlobalKey<FormState>();

  String? _selectedCategory;

  List<String> _selectedTags = ['food'];

  final List<AppDropdownItem<String>> _categories = [
    const AppDropdownItem(
      value: 'food',
      label: 'Food & Dining',
      icon: Icons.restaurant,
      subtitle: 'Restaurants and groceries',
    ),
    const AppDropdownItem(
      value: 'travel',
      label: 'Travel',
      icon: Icons.flight,
    ),
    const AppDropdownItem(
      value: 'shopping',
      label: 'Shopping',
      icon: Icons.shopping_bag,
    ),
    const AppDropdownItem(
      value: 'bills',
      label: 'Bills & Utilities',
      icon: Icons.receipt_long,
    ),
    const AppDropdownItem(
      value: 'health',
      label: 'Health',
      icon: Icons.medical_services,
    ),
    const AppDropdownItem(
      value: 'disabled',
      label: 'Disabled Option',
      enabled: false,
    ),
  ];

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Dropdown form submitted successfully!'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('AppDropdown Preview'),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final maxWidth = constraints.maxWidth < 600
              ? constraints.maxWidth
              : 600.0;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: maxWidth,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Single Selection',
                        style: textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppSpacing.sm),

                      AppDropdown<String>(
                        items: _categories,
                        value: _selectedCategory,
                        label: 'Expense Category',
                        hintText: 'Choose a category',
                        prefixIcon: Icons.category,
                        searchable: true,
                        clearable: true,
                        validator: (value) {
                          if (value == null) {
                            return 'Please select a category';
                          }
                          return null;
                        },
                        onChanged: (value) {
                          setState(() {
                            _selectedCategory = value;
                          });
                        },
                      ),

                      const SizedBox(height: AppSpacing.xl),

                      Text(
                        'Multiple Selection',
                        style: textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppSpacing.sm),

                      AppDropdown<String>(
                        items: _categories,
                        selectionMode:
                            AppDropdownSelectionMode.multiple,
                        selectedValues: _selectedTags,
                        label: 'Expense Tags',
                        hintText: 'Choose tags',
                        prefixIcon: Icons.local_offer,
                        searchable: true,
                        clearable: true,
                        multiValidator: (values) {
                          if (values!.isEmpty) {
                            return 'Please select at least one tag';
                          }
                          return null;
                        },
                        onMultiChanged: (values) {
                          setState(() {
                            _selectedTags = values;
                          });
                        },
                      ),

                      const SizedBox(height: AppSpacing.xl),

                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: _submitForm,
                          child: const Text('Validate Form'),
                        ),
                      ),

                      const SizedBox(height: AppSpacing.lg),

                      Text(
                        'Current Selection',
                        style: textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppSpacing.sm),

                      Text(
                        'Category: ${_selectedCategory ?? "None"}',
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Tags: ${_selectedTags.join(", ")}',
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

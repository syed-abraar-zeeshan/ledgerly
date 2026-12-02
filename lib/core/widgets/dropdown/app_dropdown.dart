import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:ledgerly/app/theme/app_breakpoints.dart';
import 'package:ledgerly/app/theme/app_radius.dart';
import 'package:ledgerly/app/theme/app_sizes.dart';
import 'package:ledgerly/app/theme/app_spacing.dart';
import 'package:ledgerly/core/widgets/dropdown/app_dropdown_item.dart';
import 'package:ledgerly/core/widgets/dropdown/app_dropdown_selection_mode.dart';

class AppDropdown<T> extends StatefulWidget {
  const AppDropdown({
    super.key,
    required this.items,
    this.value,
    this.selectedValues = const [],
    this.onChanged,
    this.onMultiChanged,
    this.selectionMode = AppDropdownSelectionMode.single,
    this.label,
    this.hintText = 'Select an option',
    this.searchHintText = 'Search options...',
    this.prefixIcon,
    this.validator,
    this.multiValidator,
    this.enabled = true,
    this.searchable = true,
    this.clearable = false,
    this.isLoading = false,
    this.errorText,
    this.emptyText = 'No options found',
    this.decoration,
    this.itemBuilder,
    this.selectedItemBuilder,
  });

  final List<AppDropdownItem<T>> items;

  final T? value;
  final List<T> selectedValues;

  final ValueChanged<T?>? onChanged;
  final ValueChanged<List<T>>? onMultiChanged;

  final AppDropdownSelectionMode selectionMode;

  final String? label;
  final String hintText;
  final String searchHintText;

  final IconData? prefixIcon;

  final FormFieldValidator<T>? validator;
  final FormFieldValidator<List<T>>? multiValidator;

  final bool enabled;
  final bool searchable;
  final bool clearable;
  final bool isLoading;

  final String? errorText;
  final String emptyText;

  final InputDecoration? decoration;

  final Widget Function(
    BuildContext context,
    AppDropdownItem<T> item,
    bool selected,
  )?
  itemBuilder;

  final Widget Function(BuildContext context, T? value)? selectedItemBuilder;

  @override
  State<AppDropdown<T>> createState() => _AppDropdownState<T>();
}

class _AppDropdownState<T> extends State<AppDropdown<T>> {
  GlobalKey<FormFieldState<Object?>> _fieldKey =
      GlobalKey<FormFieldState<Object?>>();

  bool get isMultiple =>
      widget.selectionMode == AppDropdownSelectionMode.multiple;

  @override
  void didUpdateWidget(covariant AppDropdown<T> oldWidget) {
    super.didUpdateWidget(oldWidget);

    final modeChanged = oldWidget.selectionMode != widget.selectionMode;

    final singleValueChanged = oldWidget.value != widget.value;

    final multipleValuesChanged = !listEquals(
      oldWidget.selectedValues,
      widget.selectedValues,
    );

    final externalValueChanged =
        modeChanged ||
        (isMultiple ? multipleValuesChanged : singleValueChanged);

    if (externalValueChanged) {
      // Recreate FormField with the latest external value.
      // This also resets its validation/touched state.
      _fieldKey = GlobalKey<FormFieldState<Object?>>();
    }
  }

  @override
  Widget build(BuildContext context) {
    return FormField<Object?>(
      key: _fieldKey,
      initialValue: isMultiple
          ? List<T>.from(widget.selectedValues)
          : widget.value,
      validator: (fieldValue) {
        if (isMultiple) {
          return widget.multiValidator?.call((fieldValue as List<T>?) ?? <T>[]);
        }

        return widget.validator?.call(fieldValue as T?);
      },
      builder: (field) {
        final colorScheme = Theme.of(context).colorScheme;
        final textTheme = Theme.of(context).textTheme;

        final currentValue = field.value;

        final currentValues = isMultiple
            ? List<T>.from((currentValue as List<T>?) ?? <T>[])
            : <T>[];

        AppDropdownItem<T>? selectedItem;

        if (!isMultiple) {
          for (final item in widget.items) {
            if (item.value == currentValue) {
              selectedItem = item;
              break;
            }
          }
        }

        final effectiveDecoration =
            (widget.decoration ??
                    InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        borderSide: BorderSide(
                          color: colorScheme.outline,
                          width: AppSizes.borderWidth,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        borderSide: BorderSide(
                          color: colorScheme.primary,
                          width: AppSizes.focusedBorderWidth,
                        ),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.sm,
                      ),
                    ))
                .copyWith(
                  labelText: widget.label,
                  hintText: widget.hintText,
                  prefixIcon: widget.prefixIcon == null
                      ? null
                      : Icon(widget.prefixIcon),
                  enabled: widget.enabled,
                  errorText: field.errorText ?? widget.errorText,
                  suffixIcon: _buildSuffix(context, field, currentValue),
                );

        final Widget selectedContent;

        if (isMultiple) {
          if (currentValues.isEmpty) {
            selectedContent = _buildHint(colorScheme, textTheme);
          } else {
            selectedContent = Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: currentValues.map((value) {
                AppDropdownItem<T>? option;

                for (final item in widget.items) {
                  if (item.value == value) {
                    option = item;
                    break;
                  }
                }

                return Chip(
                  label: Text(option?.label ?? value.toString()),
                  visualDensity: VisualDensity.compact,
                  onDeleted: widget.enabled
                      ? () {
                          final updated = List<T>.from(currentValues)
                            ..remove(value);

                          field.didChange(updated);
                          widget.onMultiChanged?.call(updated);
                        }
                      : null,
                );
              }).toList(),
            );
          }
        } else if (selectedItem != null) {
          selectedContent = widget.selectedItemBuilder != null
              ? widget.selectedItemBuilder!(context, currentValue as T?)
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (selectedItem.icon != null) ...[
                      Icon(selectedItem.icon, size: AppSizes.iconMedium),
                      const SizedBox(width: AppSpacing.xs),
                    ],
                    Flexible(
                      child: Text(
                        selectedItem.label,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodyLarge,
                      ),
                    ),
                  ],
                );
        } else {
          selectedContent = _buildHint(colorScheme, textTheme);
        }

        return InkWell(
          onTap: !widget.enabled || widget.isLoading
              ? null
              : () => _openPicker(context, field, currentValue, currentValues),
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: InputDecorator(
            decoration: effectiveDecoration,
            isEmpty: isMultiple ? currentValues.isEmpty : currentValue == null,
            child: Row(
              children: [
                Expanded(child: selectedContent),
                Icon(
                  Icons.arrow_drop_down,
                  color: widget.enabled
                      ? colorScheme.onSurfaceVariant
                      : colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHint(ColorScheme colorScheme, TextTheme textTheme) {
    return Text(
      widget.hintText,
      style: textTheme.bodyLarge?.copyWith(color: colorScheme.onSurfaceVariant),
    );
  }

  Widget? _buildSuffix(
    BuildContext context,
    FormFieldState<Object?> field,
    Object? currentValue,
  ) {
    final hasValue = isMultiple
        ? (currentValue as List<T>?)?.isNotEmpty ?? false
        : currentValue != null;

    if (widget.isLoading) {
      return Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: SizedBox(
          height: AppSizes.loaderSize,
          width: AppSizes.loaderSize,
          child: CircularProgressIndicator(
            strokeWidth: AppSizes.loaderStrokeWidth,
          ),
        ),
      );
    }

    if (widget.clearable && hasValue && widget.enabled) {
      return IconButton(
        tooltip: 'Clear selection',
        onPressed: () {
          final clearedValue = isMultiple ? <T>[] : null;

          field.didChange(clearedValue);

          if (isMultiple) {
            widget.onMultiChanged?.call(<T>[]);
          } else {
            widget.onChanged?.call(null);
          }
        },
        icon: const Icon(Icons.close),
      );
    }

    return null;
  }

  Future<void> _openPicker(
    BuildContext context,
    FormFieldState<Object?> field,
    Object? currentValue,
    List<T> currentValues,
  ) async {
    final width = MediaQuery.sizeOf(context).width;

    final picker = _AppDropdownPicker<T>(
      items: widget.items,
      selectedValue: isMultiple ? null : currentValue as T?,
      selectedValues: currentValues,
      isMultiple: isMultiple,
      searchable: widget.searchable,
      searchHintText: widget.searchHintText,
      emptyText: widget.emptyText,
      isLoading: widget.isLoading,
      errorText: widget.errorText,
      itemBuilder: widget.itemBuilder,
    );

    final Object? result;

    if (width < AppBreakpoints.mobile) {
      result = await showModalBottomSheet<Object?>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        backgroundColor: Colors.transparent,
        builder: (_) => FractionallySizedBox(heightFactor: 0.8, child: picker),
      );
    } else {
      result = await showDialog<Object?>(
        context: context,
        builder: (_) => Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSizes.dialogMaxWidth,
              maxHeight:
                  AppSizes.dropdownMaxHeight +
                  AppSizes.dropdownSearchHeight +
                  AppSizes.dialogHeaderHeight,
            ),
            child: picker,
          ),
        ),
      );
    }

    if (!context.mounted || result == null) return;

    field.didChange(result);

    if (isMultiple) {
      widget.onMultiChanged?.call(List<T>.from(result as List<T>));
    } else {
      widget.onChanged?.call(result as T);
    }
  }
}

class _AppDropdownPicker<T> extends StatefulWidget {
  const _AppDropdownPicker({
    required this.items,
    required this.selectedValue,
    required this.selectedValues,
    required this.isMultiple,
    required this.searchable,
    required this.searchHintText,
    required this.emptyText,
    required this.isLoading,
    required this.errorText,
    required this.itemBuilder,
  });

  final List<AppDropdownItem<T>> items;
  final T? selectedValue;
  final List<T> selectedValues;

  final bool isMultiple;
  final bool searchable;

  final String searchHintText;
  final String emptyText;

  final bool isLoading;
  final String? errorText;

  final Widget Function(
    BuildContext context,
    AppDropdownItem<T> item,
    bool selected,
  )?
  itemBuilder;

  @override
  State<_AppDropdownPicker<T>> createState() => _AppDropdownPickerState<T>();
}

class _AppDropdownPickerState<T> extends State<_AppDropdownPicker<T>> {
  late List<T> _selectedValues;
  late T? _selectedValue;

  String _query = '';

  @override
  void initState() {
    super.initState();

    _selectedValue = widget.selectedValue;
    _selectedValues = List<T>.from(widget.selectedValues);
  }

  List<AppDropdownItem<T>> get _filteredItems {
    if (!widget.searchable || _query.trim().isEmpty) {
      return widget.items;
    }

    final query = _query.trim().toLowerCase();

    return widget.items.where((item) {
      return item.label.toLowerCase().contains(query) ||
          (item.subtitle?.toLowerCase().contains(query) ?? false);
    }).toList();
  }

  void _toggleItem(T value) {
    setState(() {
      if (_selectedValues.contains(value)) {
        _selectedValues.remove(value);
      } else {
        _selectedValues.add(value);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Material(
        color: colorScheme.surface,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSizes.bottomSheetRadius),
          bottom: Radius.circular(AppRadius.lg),
        ),
        clipBehavior: Clip.antiAlias,
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.isMultiple
                            ? 'Select options'
                            : 'Select an option',
                        style: textTheme.titleMedium,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Close',
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),

              if (widget.searchable)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                  child: TextField(
                    onChanged: (value) {
                      setState(() => _query = value);
                    },
                    decoration: InputDecoration(
                      hintText: widget.searchHintText,
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                    ),
                  ),
                ),

              const SizedBox(height: AppSpacing.sm),

              if (widget.isLoading)
                const Expanded(
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (widget.errorText != null)
                Expanded(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Text(
                        widget.errorText!,
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium?.copyWith(
                          color: colorScheme.error,
                        ),
                      ),
                    ),
                  ),
                )
              else if (_filteredItems.isEmpty)
                Expanded(child: Center(child: Text(widget.emptyText)))
              else
                Flexible(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxHeight: AppSizes.dropdownMaxHeight,
                    ),
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: _filteredItems.length,
                      itemBuilder: (context, index) {
                        final item = _filteredItems[index];

                        final selected = widget.isMultiple
                            ? _selectedValues.contains(item.value)
                            : _selectedValue == item.value;

                        return InkWell(
                          onTap: !item.enabled
                              ? null
                              : () {
                                  if (widget.isMultiple) {
                                    _toggleItem(item.value);
                                  } else {
                                    Navigator.pop(context, item.value);
                                  }
                                },
                          child: widget.itemBuilder != null
                              ? widget.itemBuilder!(context, item, selected)
                              : ListTile(
                                  enabled: item.enabled,
                                  leading: item.icon == null
                                      ? null
                                      : Icon(item.icon),
                                  title: Text(item.label),
                                  subtitle: item.subtitle == null
                                      ? null
                                      : Text(item.subtitle!),
                                  trailing: widget.isMultiple
                                      ? Icon(
                                          selected
                                              ? Icons.check_box
                                              : Icons.check_box_outline_blank,
                                          color: selected
                                              ? colorScheme.primary
                                              : colorScheme.onSurfaceVariant,
                                        )
                                      : selected
                                      ? Icon(
                                          Icons.check,
                                          color: colorScheme.primary,
                                        )
                                      : null,
                                ),
                        );
                      },
                    ),
                  ),
                ),

              if (widget.isMultiple)
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () {
                        Navigator.pop(context, List<T>.from(_selectedValues));
                      },
                      child: const Text('Done'),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

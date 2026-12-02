import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:ledgerly/app/theme/app_radius.dart';
import 'package:ledgerly/app/theme/app_spacing.dart';

class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,

    // Text control
    this.controller,
    this.initialValue,
    this.focusNode,

    // Decoration
    this.label,
    this.hintText,
    this.helperText,
    this.errorText,
    this.prefixIcon,
    this.suffixIcon,
    this.prefixText,
    this.suffixText,
    this.decoration,

    // Input configuration
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.textAlign = TextAlign.start,
    this.textDirection,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.maxLengthEnforcement,
    this.inputFormatters,
    this.expands = false,
    this.scrollPadding = const EdgeInsets.all(20),

    // Validation
    this.validator,
    this.onSaved,
    this.onReset,
    this.autovalidateMode,
    this.forceErrorText,

    // Behaviour
    this.obscureText = false,
    this.enablePasswordToggle = false,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.enableSuggestions = true,
    this.autocorrect = true,
    this.enableInteractiveSelection,
    this.enableIMEPersonalizedLearning = true,
    this.showCursor,

    // Autofill
    this.autofillHints,

    // Callbacks
    this.onChanged,
    this.onTap,
    this.onFieldSubmitted,
    this.onEditingComplete,
    this.onTapOutside,
    this.onAppPrivateCommand,

    // Cursor and text style
    this.style,
    this.cursorColor,
    this.cursorWidth = 2.0,
    this.cursorHeight,
    this.cursorRadius,

    // Advanced
    this.restorationId,
    this.buildCounter,
  }) : assert(
         controller == null || initialValue == null,
         'Controller and initialValue cannot be provided together.',
       ),
       assert(
         !expands || (maxLines == null && minLines == null),
         'When expands is true, maxLines and minLines must be null.',
       );

  final TextEditingController? controller;
  final String? initialValue;
  final FocusNode? focusNode;

  final String? label;
  final String? hintText;
  final String? helperText;
  final String? errorText;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final String? prefixText;
  final String? suffixText;
  final InputDecoration? decoration;

  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final TextAlign textAlign;
  final TextDirection? textDirection;
  final int? maxLines;
  final int? minLines;
  final int? maxLength;
  final MaxLengthEnforcement? maxLengthEnforcement;
  final List<TextInputFormatter>? inputFormatters;
  final bool expands;
  final EdgeInsets scrollPadding;

  final FormFieldValidator<String>? validator;
  final FormFieldSetter<String>? onSaved;
  final VoidCallback? onReset;
  final AutovalidateMode? autovalidateMode;
  final String? forceErrorText;

  final bool obscureText;
  final bool enablePasswordToggle;
  final bool enabled;
  final bool readOnly;
  final bool autofocus;
  final bool enableSuggestions;
  final bool autocorrect;
  final bool? enableInteractiveSelection;
  final bool enableIMEPersonalizedLearning;
  final bool? showCursor;

  final Iterable<String>? autofillHints;

  final ValueChanged<String>? onChanged;
  final GestureTapCallback? onTap;
  final ValueChanged<String>? onFieldSubmitted;
  final VoidCallback? onEditingComplete;
  final TapRegionCallback? onTapOutside;
  final AppPrivateCommandCallback? onAppPrivateCommand;

  final TextStyle? style;
  final Color? cursorColor;
  final double cursorWidth;
  final double? cursorHeight;
  final Radius? cursorRadius;

  final String? restorationId;
  final InputCounterWidgetBuilder? buildCounter;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late bool _isObscured;

  @override
  void initState() {
    super.initState();
    _isObscured = widget.obscureText;
  }

  @override
  void didUpdateWidget(covariant AppTextField oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.obscureText != widget.obscureText) {
      _isObscured = widget.obscureText;
    }
  }

  void _togglePasswordVisibility() {
    setState(() {
      _isObscured = !_isObscured;
    });
  }

  Widget? _buildSuffixIcon() {
    if (widget.enablePasswordToggle && widget.obscureText) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.suffixIcon != null) widget.suffixIcon!,
          IconButton(
            tooltip: _isObscured ? 'Show password' : 'Hide password',
            onPressed: widget.enabled ? _togglePasswordVisibility : null,
            icon: Icon(_isObscured ? Icons.visibility_off : Icons.visibility),
          ),
        ],
      );
    }

    return widget.suffixIcon;
  }

  InputDecoration _buildDecoration(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(AppRadius.md);

    final defaults = InputDecoration(
      labelText: widget.label,
      hintText: widget.hintText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      prefixText: widget.prefixText,
      suffixText: widget.suffixText,
      prefixIcon: widget.prefixIcon == null ? null : Icon(widget.prefixIcon),
      suffixIcon: _buildSuffixIcon(),
      filled: true,
      fillColor: colorScheme.surface,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.sm,
      ),
      border: OutlineInputBorder(borderRadius: radius),
      enabledBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: colorScheme.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: colorScheme.secondary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: colorScheme.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: colorScheme.error, width: 1.5),
      ),
    );

    final custom = widget.decoration;

    if (custom == null) {
      return defaults;
    }

    return defaults.copyWith(
      labelText: custom.labelText ?? defaults.labelText,
      hintText: custom.hintText ?? defaults.hintText,
      helperText: custom.helperText ?? defaults.helperText,
      errorText: custom.errorText ?? defaults.errorText,
      prefixText: custom.prefixText ?? defaults.prefixText,
      suffixText: custom.suffixText ?? defaults.suffixText,
      prefixIcon: custom.prefixIcon ?? defaults.prefixIcon,
      suffixIcon: custom.suffixIcon ?? defaults.suffixIcon,
      filled: custom.filled ?? defaults.filled,
      fillColor: custom.fillColor ?? defaults.fillColor,
      contentPadding: custom.contentPadding ?? defaults.contentPadding,
      border: custom.border ?? defaults.border,
      enabledBorder: custom.enabledBorder ?? defaults.enabledBorder,
      focusedBorder: custom.focusedBorder ?? defaults.focusedBorder,
      errorBorder: custom.errorBorder ?? defaults.errorBorder,
      focusedErrorBorder:
          custom.focusedErrorBorder ?? defaults.focusedErrorBorder,
      constraints: custom.constraints ?? defaults.constraints,
      counterText: custom.counterText,
      semanticCounterText: custom.semanticCounterText,
    );
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      initialValue: widget.initialValue,
      focusNode: widget.focusNode,
      decoration: _buildDecoration(context),
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      textCapitalization: widget.textCapitalization,
      textAlign: widget.textAlign,
      textDirection: widget.textDirection,
      maxLines: widget.obscureText ? 1 : widget.maxLines,
      minLines: widget.obscureText ? null : widget.minLines,
      maxLength: widget.maxLength,
      maxLengthEnforcement: widget.maxLengthEnforcement,
      inputFormatters: widget.inputFormatters,
      expands: widget.expands,
      scrollPadding: widget.scrollPadding,
      validator: widget.validator,
      onSaved: widget.onSaved,
      // onReset: widget.onReset,
      autovalidateMode: widget.autovalidateMode,
      forceErrorText: widget.forceErrorText,
      obscureText: widget.obscureText && _isObscured,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      autofocus: widget.autofocus,
      enableSuggestions: widget.enableSuggestions,
      autocorrect: widget.autocorrect,
      enableInteractiveSelection: widget.enableInteractiveSelection,
      enableIMEPersonalizedLearning: widget.enableIMEPersonalizedLearning,
      showCursor: widget.showCursor,
      autofillHints: widget.autofillHints,
      onChanged: widget.onChanged,
      onTap: widget.onTap,
      onFieldSubmitted: widget.onFieldSubmitted,
      onEditingComplete: widget.onEditingComplete,
      onTapOutside: widget.onTapOutside,
      onAppPrivateCommand: widget.onAppPrivateCommand,
      style: widget.style,
      cursorColor: widget.cursorColor,
      cursorWidth: widget.cursorWidth,
      cursorHeight: widget.cursorHeight,
      cursorRadius: widget.cursorRadius,
      restorationId: widget.restorationId,
      buildCounter: widget.buildCounter,
    );
  }
}

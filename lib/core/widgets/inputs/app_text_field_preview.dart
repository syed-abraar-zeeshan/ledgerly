import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:ledgerly/app/theme/app_breakpoints.dart';
import 'package:ledgerly/app/theme/app_spacing.dart';
import 'package:ledgerly/core/widgets/inputs/app_text_field.dart';

class AppTextFieldPreview extends StatefulWidget {
  const AppTextFieldPreview({super.key});

  @override
  State<AppTextFieldPreview> createState() => _AppTextFieldPreviewState();
}

class _AppTextFieldPreviewState extends State<AppTextFieldPreview> {
  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _amountController = TextEditingController();

  final _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('All fields are valid!')));
    }
  }

  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    }

    if (!_emailRegex.hasMatch(value.trim())) {
      return 'Enter a valid email address';
    }

    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }

    if (value.length < 6) {
      return 'Minimum 6 characters required';
    }

    return null;
  }

  String? _validateAmount(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Amount is required';
    }

    final amount = double.tryParse(value);

    if (amount == null || amount <= 0) {
      return 'Enter a valid amount';
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('AppTextField Preview')),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;

          final maxWidth = width < AppBreakpoints.mobile
              ? width
              : width < AppBreakpoints.tablet
              ? 700.0
              : 600.0;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Email Field
                      Text('Email Field', style: textTheme.titleMedium),
                      const SizedBox(height: AppSpacing.sm),

                      AppTextField(
                        controller: _emailController,
                        label: 'Email Address',
                        hintText: 'Enter your email',
                        prefixIcon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.email],
                        validator: _validateEmail,
                      ),

                      const SizedBox(height: AppSpacing.lg),

                      // Password Field
                      Text('Password Field', style: textTheme.titleMedium),
                      const SizedBox(height: AppSpacing.sm),

                      AppTextField(
                        controller: _passwordController,
                        label: 'Password',
                        hintText: 'Enter your password',
                        prefixIcon: Icons.lock_outline,
                        obscureText: true,
                        enablePasswordToggle: true,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.password],
                        validator: _validatePassword,
                      ),

                      const SizedBox(height: AppSpacing.lg),

                      // Amount Field
                      Text('Amount Field', style: textTheme.titleMedium),
                      const SizedBox(height: AppSpacing.sm),

                      AppTextField(
                        controller: _amountController,
                        label: 'Amount',
                        hintText: 'Enter amount',
                        prefixText: '₹ ',
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                            RegExp(r'^\d*\.?\d{0,2}'),
                          ),
                        ],
                        validator: _validateAmount,
                      ),

                      const SizedBox(height: AppSpacing.lg),

                      // Custom Decoration
                      Text('Custom Decoration', style: textTheme.titleMedium),
                      const SizedBox(height: AppSpacing.sm),

                      const AppTextField(
                        decoration: InputDecoration(
                          hintText: 'Custom hint with default styling',
                        ),
                      ),

                      const SizedBox(height: AppSpacing.xl),

                      // Submit Button
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: _submitForm,
                          child: const Text('Validate Form'),
                        ),
                      ),

                      const SizedBox(height: AppSpacing.lg),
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

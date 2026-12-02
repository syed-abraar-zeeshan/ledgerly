import 'package:flutter/material.dart';

class AppDropdownItem<T> {
  const AppDropdownItem({
    required this.value,
    required this.label,
    this.icon,
    this.enabled = true,
    this.subtitle,
  });

  final T value;
  final String label;
  final IconData? icon;
  final bool enabled;
  final String? subtitle;
}

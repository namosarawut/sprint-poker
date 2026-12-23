import 'package:flutter/material.dart';
import 'package:sprint_poker/config/app_theme.dart';

enum TextFieldType { singleLine, multiLine }

class CustomTextFormField extends StatelessWidget {
  final String title;
  final TextEditingController controller;
  final IconData icon;
  final bool required;
  final String? label;
  final String? errorRequiredMessage;
  final TextFieldType type;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onSubmitted;

  const CustomTextFormField({
    super.key,
    required this.title,
    required this.controller,
    required this.icon,
    required this.required,
    this.label,
    this.errorRequiredMessage,
    this.type = TextFieldType.singleLine,
    this.validator,
    this.onSubmitted,
  });

  String? _validate(String? value) {
    if (required && (value == null || value.trim().isEmpty)) {
      return errorRequiredMessage ?? '${label ?? title} is required';
    }
    return validator?.call(value);
  }

  @override
  Widget build(BuildContext context) {
    final multiLine = type == TextFieldType.multiLine;
    final field = TextFormField(
      controller: controller,
      minLines: multiLine ? 4 : 1,
      maxLines: multiLine ? 8 : 1,
      validator: _validate,
      onFieldSubmitted: onSubmitted,
      decoration: InputDecoration(
        hintText: title,
        prefixIcon: multiLine ? null : Icon(icon, size: 20, color: AppColors.muted),
      ),
    );
    if (label == null) return field;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label!, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        field,
      ],
    );
  }
}

class CustomTextFormFieldMultiLine extends StatelessWidget {
  final String title;
  final TextEditingController controller;
  final IconData icon;
  final int maxLines;

  const CustomTextFormFieldMultiLine({
    super.key,
    required this.title,
    required this.controller,
    required this.icon,
    this.maxLines = 8,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        hintText: title,
        prefixIcon: Icon(icon, size: 20, color: AppColors.muted),
      ),
    );
  }
}

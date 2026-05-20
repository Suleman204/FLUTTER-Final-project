import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_radius.dart';
import '../constants/app_spacing.dart';
import '../constants/app_typography.dart';

class AppDropdown<T> extends StatelessWidget {
  final String labelText;
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final void Function(T?)? onChanged;
  final String? Function(T?)? validator;
  final String? hintText;

  const AppDropdown({
    super.key,
    required this.labelText,
    required this.items,
    this.value,
    this.onChanged,
    this.validator,
    this.hintText,
  });

  @override
  Widget build(BuildContext context) {
    final isDark =
        Theme.of(context).brightness == Brightness.dark;

    final textColor = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;

    final secondaryText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    final borderColor = isDark
        ? AppColors.darkOutline
        : AppColors.lightOutline;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          labelText,
          style: AppTypography.labelLg(color: secondaryText),
        ),
        const SizedBox(height: AppSpacing.xs),

        DropdownButtonFormField<T>(
          value: value,
          items: items,
          onChanged: onChanged,
          validator: validator,

          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            color: secondaryText,
          ),

          dropdownColor: isDark
              ? AppColors.darkSurface
              : AppColors.lightSurface,

          style: AppTypography.bodyMd(color: textColor),

          decoration: InputDecoration(
            hintText: hintText,
            hintStyle:
                AppTypography.bodyMd(color: secondaryText),

            fillColor: isDark
                ? AppColors.darkSurface
                : const Color(0xFFF1F5F9),

            filled: true,

            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm + 4,
            ),

            enabledBorder: OutlineInputBorder(
              borderRadius: AppRadius.baseBorder,
              borderSide:
                  BorderSide(color: borderColor),
            ),

            focusedBorder: const OutlineInputBorder(
              borderRadius: AppRadius.baseBorder,
              borderSide: BorderSide(
                color: AppColors.emeraldPrimary,
                width: 1.5,
              ),
            ),

            errorBorder: const OutlineInputBorder(
              borderRadius: AppRadius.baseBorder,
              borderSide: BorderSide(
                color: AppColors.error,
              ),
            ),

            focusedErrorBorder: const OutlineInputBorder(
              borderRadius: AppRadius.baseBorder,
              borderSide: BorderSide(
                color: AppColors.error,
                width: 1.5,
              ),
            ),

            errorStyle:
                AppTypography.labelSm(color: AppColors.error),
          ),
        ),
      ],
    );
  }
}
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_tokens.dart';

/// Reusable labeled dropdown matching [PharmaTextField] pixel-for-pixel.
///
/// Renders the external top label (`13px`, `w600`, `#334155`, `6px` gap),
/// `12px` radius `#FFFFFF` fill, `1px` `#CBD5E1` enabled border, `1.5px`
/// `#0F7B55` focused border, `Icons.keyboard_arrow_down_rounded` (`#64748B`),
/// and flush-left validation messages up to 2 lines.
class PharmaDropdownField<T> extends StatelessWidget {
  const PharmaDropdownField({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    this.hintText,
    this.validator,
    this.enabled = true,
    this.isExpanded = true,
  });

  final String label;
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final String? hintText;
  final FormFieldValidator<T>? validator;
  final bool enabled;
  final bool isExpanded;

  @override
  Widget build(BuildContext context) {
    return FormField<T>(
      initialValue: value,
      validator: validator,
      enabled: enabled,
      builder: (field) {
        final hasError = field.hasError && field.errorText != null;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppTokens.textLabel,
              ),
            ),
            const SizedBox(height: 6),
            DropdownButtonFormField<T>(
              initialValue: value,
              isExpanded: isExpanded,
              items: items,
              onChanged: enabled
                  ? (next) {
                      field.didChange(next);
                      onChanged?.call(next);
                    }
                  : null,
              icon: const Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 20,
                color: AppTokens.textSecondary,
              ),
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppTokens.textPrimary,
              ),
              dropdownColor: AppTokens.surface,
              borderRadius: BorderRadius.circular(AppTokens.radiusInput),
              decoration: InputDecoration(
                hintText: hintText,
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 14,
                ),
                error: hasError ? const SizedBox.shrink() : null,
                errorStyle: const TextStyle(height: 0, fontSize: 0),
              ),
            ),
            if (hasError) ...[
              const SizedBox(height: 6),
              Text(
                field.errorText!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.left,
                style: GoogleFonts.inter(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                  color: AppTokens.error,
                  height: 1.25,
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

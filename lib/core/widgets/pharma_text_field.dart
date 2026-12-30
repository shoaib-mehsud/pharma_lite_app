import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_tokens.dart';
import '../utils/formatters.dart';

/// Reusable labeled input field for PharmaLite POS.
///
/// Places the label above the input (`13px`, `w600`, `#334155`, `6px` gap),
/// supports an optional right-aligned action widget (such as
/// `"Forgot Password?"`), optional `prefixBadge` (`"Rs."`, `"%"`), optional
/// `suffixText` (`"units"`), preserves `#64748B` suffix icons in error states,
/// and renders flush-left validation messages up to 2 lines.
class PharmaTextField extends StatefulWidget {
  const PharmaTextField({
    super.key,
    required this.label,
    this.controller,
    this.initialValue,
    this.hintText,
    this.labelAction,
    this.prefixIcon,
    this.prefixBadge,
    this.suffixIcon,
    this.suffixText,
    this.validator,
    this.onChanged,
    this.onFieldSubmitted,
    this.onSaved,
    this.onTap,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.obscureText = false,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.autocorrect = true,
    this.enableSuggestions = true,
    this.useTabularFigures = false,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.inputFormatters,
    this.focusNode,
    this.autovalidateMode,
    this.autofillHints,
  }) : assert(
         initialValue == null || controller == null,
         'Cannot provide both an initialValue and a controller.',
       );

  final String label;
  final TextEditingController? controller;
  final String? initialValue;
  final String? hintText;
  final Widget? labelAction;
  final Widget? prefixIcon;
  final String? prefixBadge;
  final Widget? suffixIcon;
  final String? suffixText;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;
  final FormFieldSetter<String>? onSaved;
  final VoidCallback? onTap;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final bool obscureText;
  final bool enabled;
  final bool readOnly;
  final bool autofocus;
  final bool autocorrect;
  final bool enableSuggestions;
  final bool useTabularFigures;
  final int? maxLines;
  final int? minLines;
  final int? maxLength;
  final List<TextInputFormatter>? inputFormatters;
  final FocusNode? focusNode;
  final AutovalidateMode? autovalidateMode;
  final Iterable<String>? autofillHints;

  @override
  State<PharmaTextField> createState() => _PharmaTextFieldState();
}

class _PharmaTextFieldState extends State<PharmaTextField> {
  final GlobalKey<FormFieldState<String>> _fieldKey =
      GlobalKey<FormFieldState<String>>();
  TextEditingController? _internalController;

  TextEditingController get _effectiveController =>
      widget.controller ?? _internalController!;

  @override
  void initState() {
    super.initState();
    if (widget.controller == null) {
      _internalController = TextEditingController(text: widget.initialValue);
    }
    _effectiveController.addListener(_handleControllerChanged);
  }

  @override
  void didUpdateWidget(covariant PharmaTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      final oldController = oldWidget.controller ?? _internalController;
      oldController?.removeListener(_handleControllerChanged);

      if (widget.controller == null) {
        _internalController ??= TextEditingController(
          text: oldWidget.controller?.text ?? widget.initialValue,
        );
      } else {
        _internalController?.dispose();
        _internalController = null;
      }

      _effectiveController.addListener(_handleControllerChanged);
      final currentText = _effectiveController.text;
      if (_fieldKey.currentState?.value != currentText) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            _fieldKey.currentState?.didChange(currentText);
          }
        });
      }
    }
  }

  void _handleControllerChanged() {
    final fieldState = _fieldKey.currentState;
    if (fieldState != null && fieldState.value != _effectiveController.text) {
      fieldState.didChange(_effectiveController.text);
    }
  }

  @override
  void dispose() {
    _effectiveController.removeListener(_handleControllerChanged);
    _internalController?.dispose();
    super.dispose();
  }

  Widget? _buildPrefix() {
    if (widget.prefixBadge != null) {
      return Padding(
        padding: const EdgeInsets.only(left: 12, right: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.prefixBadge!,
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF475569),
              ),
            ),
            const SizedBox(width: 8),
            Container(width: 1, height: 20, color: AppTokens.border),
          ],
        ),
      );
    }
    return widget.prefixIcon;
  }

  Widget? _buildSuffix() {
    if (widget.suffixIcon != null) return widget.suffixIcon;
    if (widget.suffixText != null) {
      return Padding(
        padding: const EdgeInsets.only(left: 6, right: 12),
        child: Text(
          widget.suffixText!,
          style: GoogleFonts.inter(
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
            color: AppTokens.textSecondary,
          ),
        ),
      );
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return FormField<String>(
      key: _fieldKey,
      initialValue: _effectiveController.text,
      validator: widget.validator,
      onSaved: widget.onSaved,
      enabled: widget.enabled,
      autovalidateMode: widget.autovalidateMode,
      builder: (field) {
        final hasError = field.hasError && field.errorText != null;
        final baseTextStyle = GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: widget.enabled
              ? AppTokens.textPrimary
              : AppTokens.textSecondary,
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.label,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppTokens.textLabel,
                    ),
                  ),
                ),
                if (widget.labelAction != null) ...[
                  const SizedBox(width: 8),
                  widget.labelAction!,
                ],
              ],
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _effectiveController,
              focusNode: widget.focusNode,
              keyboardType: widget.keyboardType,
              textInputAction: widget.textInputAction,
              textCapitalization: widget.textCapitalization,
              obscureText: widget.obscureText,
              enabled: widget.enabled,
              readOnly: widget.readOnly,
              autofocus: widget.autofocus,
              autocorrect: widget.autocorrect,
              enableSuggestions: widget.enableSuggestions,
              maxLines: widget.obscureText ? 1 : widget.maxLines,
              minLines: widget.minLines,
              maxLength: widget.maxLength,
              inputFormatters: widget.inputFormatters,
              autofillHints: widget.autofillHints,
              onTap: widget.onTap,
              onSubmitted: widget.onFieldSubmitted,
              onChanged: (value) {
                field.didChange(value);
                widget.onChanged?.call(value);
              },
              style: widget.useTabularFigures
                  ? baseTextStyle.tabular
                  : baseTextStyle,
              cursorColor: AppTokens.primary,
              decoration: InputDecoration(
                hintText: widget.hintText,
                prefixIcon: _buildPrefix(),
                prefixIconConstraints: widget.prefixBadge != null
                    ? const BoxConstraints(minWidth: 0, minHeight: 0)
                    : null,
                suffixIcon: _buildSuffix(),
                suffixIconConstraints: widget.suffixText != null
                    ? const BoxConstraints(minWidth: 0, minHeight: 0)
                    : null,
                // Triggers errorBorder/focusedErrorBorder while hiding
                // OutlineInputBorder's indented helper/error slot.
                error: hasError ? const SizedBox.shrink() : null,
                errorStyle: const TextStyle(height: 0, fontSize: 0),
                suffixIconColor: WidgetStateColor.resolveWith(
                  (_) => AppTokens.textSecondary,
                ),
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

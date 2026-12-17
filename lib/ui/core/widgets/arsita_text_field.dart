import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../themes/app_colors.dart';
import '../themes/app_radii.dart';
import '../themes/app_sizes.dart';
import '../themes/app_spacing.dart';
import '../themes/app_text.dart';

/// Labelled text input for forms (reason of a leave request, PIN fields).
///
/// Look follows the leave form of the web: 13 sp label above the field, white
/// field with a warm border and 10 dp corners, and a soft ring while focused
/// (web css/account.css:738-778, `#popupCuti #cutiFormSection input`). The
/// field is at least 48 dp high, not the web's 44.
///
/// Screen readers get [label] as the name of the field. [errorText] is shown
/// under the field and read with it.
///
/// ```dart
/// ArsitaTextField(
///   label: 'Alasan Pengajuan',
///   controller: reasonController,
///   minLines: 3,
///   maxLines: 5,
/// )
/// ```
class ArsitaTextField extends StatefulWidget {
  const ArsitaTextField({
    super.key,
    required this.label,
    this.controller,
    this.hint,
    this.errorText,
    this.keyboardType,
    this.textInputAction,
    this.minLines,
    this.maxLines = 1,
    this.maxLength,
    this.enabled = true,
    this.obscureText = false,
    this.onChanged,
    this.onSubmitted,
    this.inputFormatters,
    this.focusNode,
  });

  final String label;
  final TextEditingController? controller;
  final String? hint;
  final String? errorText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final int? minLines;
  final int? maxLines;
  final int? maxLength;
  final bool enabled;
  final bool obscureText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final List<TextInputFormatter>? inputFormatters;
  final FocusNode? focusNode;

  @override
  State<ArsitaTextField> createState() => _ArsitaTextFieldState();
}

class _ArsitaTextFieldState extends State<ArsitaTextField> {
  bool _focused = false;

  OutlineInputBorder _border(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadii.r10),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasError = widget.errorText != null && widget.errorText!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: Text(
            widget.label,
            style: AppText.label.copyWith(color: AppColors.mutedWarm),
          ),
        ),
        const SizedBox(height: AppSpacing.s7),
        Focus(
          canRequestFocus: false,
          onFocusChange: (focused) => setState(() => _focused = focused),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadii.r10),
              boxShadow: _focused
                  ? const [
                      BoxShadow(
                        color: AppColors.fieldFocusRing,
                        spreadRadius: AppSpacing.s2 + 1,
                      ),
                    ]
                  : null,
            ),
            child: Semantics(
              label: widget.label,
              child: TextField(
                controller: widget.controller,
                focusNode: widget.focusNode,
                enabled: widget.enabled,
                obscureText: widget.obscureText,
                keyboardType: widget.keyboardType,
                textInputAction: widget.textInputAction,
                minLines: widget.obscureText ? 1 : widget.minLines,
                maxLines: widget.obscureText ? 1 : widget.maxLines,
                maxLength: widget.maxLength,
                inputFormatters: widget.inputFormatters,
                onChanged: widget.onChanged,
                onSubmitted: widget.onSubmitted,
                style: AppText.bodyLarge.copyWith(color: AppColors.bodyDark),
                decoration: InputDecoration(
                  hintText: widget.hint,
                  hintStyle: AppText.bodyLarge.copyWith(
                    color: AppColors.mutedText,
                  ),
                  counterText: '',
                  filled: true,
                  fillColor: AppColors.white,
                  isDense: false,
                  constraints: const BoxConstraints(
                    minHeight: AppSizes.minTouchTarget,
                  ),
                  contentPadding: const EdgeInsets.all(AppSpacing.s12),
                  border: _border(AppColors.fieldBorder),
                  enabledBorder: _border(
                    hasError
                        ? AppColors.destructiveSolid
                        : AppColors.fieldBorder,
                  ),
                  disabledBorder: _border(AppColors.softBorder),
                  focusedBorder: _border(
                    hasError ? AppColors.destructiveSolid : AppColors.primary,
                  ),
                ),
              ),
            ),
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: AppSpacing.s4),
          Text(
            widget.errorText!,
            style: AppText.caption.copyWith(color: AppColors.destructiveSolid),
          ),
        ],
      ],
    );
  }
}

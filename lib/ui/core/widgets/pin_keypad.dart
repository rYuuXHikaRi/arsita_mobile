import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../strings/app_strings.dart';
import '../themes/app_colors.dart';
import '../themes/app_radii.dart';
import '../themes/app_sizes.dart';
import '../themes/app_spacing.dart';
import '../themes/app_text.dart';

/// What a [PinKeypad] key does.
enum PinKeyType { digit, backspace, clear }

/// One key of the keypad. [digit] is set only for [PinKeyType.digit].
class PinKey {
  const PinKey.digit(String this.digit) : type = PinKeyType.digit;
  const PinKey.backspace() : type = PinKeyType.backspace, digit = null;
  const PinKey.clear() : type = PinKeyType.clear, digit = null;

  final PinKeyType type;
  final String? digit;

  /// Text drawn on the key.
  String get face => switch (type) {
    PinKeyType.digit => digit!,
    PinKeyType.backspace => AppStrings.pinBackspaceGlyph,
    PinKeyType.clear => AppStrings.pinClearGlyph,
  };

  /// Name read by a screen reader.
  String get semanticLabel => switch (type) {
    PinKeyType.digit => AppStrings.pinDigit(digit!),
    PinKeyType.backspace => AppStrings.pinBackspace,
    PinKeyType.clear => AppStrings.pinClear,
  };
}

/// Default key feedback: a light click.
void _selectionClick() => HapticFeedback.selectionClick();

/// A 3 by 4 numeric keypad for PIN entry: 1 to 9, then backspace, 0, clear.
///
/// Web: `.keypad` and `.key` (index.html:88-109, 199-212). Unlike the web
/// (clickable `div`s) each key is a real button with a name for screen
/// readers, at least [AppSizes.pinKeyHeight] high.
///
/// [onFeedback] runs before every key action. The default is a light haptic
/// click; pass your own in tests or to turn it off.
///
/// ```dart
/// PinKeypad(
///   disabled: vm.isKeypadDisabled,
///   onDigit: vm.appendDigit,
///   onBackspace: vm.backspace,
///   onClear: vm.clearPin,
/// )
/// ```
class PinKeypad extends StatelessWidget {
  const PinKeypad({
    super.key,
    required this.onDigit,
    required this.onBackspace,
    required this.onClear,
    this.disabled = false,
    this.onFeedback = _selectionClick,
  });

  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;
  final VoidCallback onClear;
  final bool disabled;
  final VoidCallback onFeedback;

  /// Key layout, row by row.
  static const List<List<PinKey>> layout = [
    [PinKey.digit('1'), PinKey.digit('2'), PinKey.digit('3')],
    [PinKey.digit('4'), PinKey.digit('5'), PinKey.digit('6')],
    [PinKey.digit('7'), PinKey.digit('8'), PinKey.digit('9')],
    [PinKey.backspace(), PinKey.digit('0'), PinKey.clear()],
  ];

  void _press(PinKey key) {
    onFeedback();
    switch (key.type) {
      case PinKeyType.digit:
        onDigit(key.digit!);
      case PinKeyType.backspace:
        onBackspace();
      case PinKeyType.clear:
        onClear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final row in layout)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.s10),
            child: Row(
              children: [
                for (var i = 0; i < row.length; i++) ...[
                  if (i > 0) const SizedBox(width: AppSpacing.s10),
                  Expanded(
                    child: _Key(
                      keyData: row[i],
                      disabled: disabled,
                      onPressed: () => _press(row[i]),
                    ),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _Key extends StatelessWidget {
  const _Key({
    required this.keyData,
    required this.disabled,
    required this.onPressed,
  });

  final PinKey keyData;
  final bool disabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: !disabled,
      label: keyData.semanticLabel,
      onTap: disabled ? null : onPressed,
      child: ExcludeSemantics(
        child: Opacity(
          opacity: disabled ? 0.5 : 1.0,
          child: Material(
            color: AppColors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadii.r10),
              side: const BorderSide(color: AppColors.loginKeyBorder),
            ),
            child: InkWell(
              onTap: disabled ? null : onPressed,
              borderRadius: BorderRadius.circular(AppRadii.r10),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AppSizes.pinKeyHeight,
                ),
                child: Center(
                  child: Text(
                    keyData.face,
                    style: AppText.keypadKey.copyWith(
                      color: AppColors.loginKeyText,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The row of dots that shows how many PIN digits were entered.
///
/// Web: `#pinDisplay` (index.html:74-86), a 48 high field with 10 dp corners.
/// Screen readers hear one summary, "PIN 2 dari 6 digit", not the dots.
class PinDots extends StatelessWidget {
  const PinDots({super.key, required this.length, required this.filled});

  /// Number of digits in a full PIN.
  final int length;

  /// Number of digits entered so far.
  final int filled;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: AppStrings.pinDigits(filled, length),
      child: ExcludeSemantics(
        child: Container(
          width: double.infinity,
          height: AppSizes.pinFieldHeight,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
          decoration: BoxDecoration(
            color: AppColors.loginFieldBg,
            borderRadius: BorderRadius.circular(AppRadii.r10),
            border: Border.all(color: AppColors.loginFieldBorder),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(length, (index) {
              final isFilled = index < filled;
              return Container(
                width: AppSizes.pinDot,
                height: AppSizes.pinDot,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isFilled ? AppColors.primaryDark : Colors.transparent,
                  border: Border.all(
                    color: isFilled
                        ? AppColors.primaryDark
                        : AppColors.fieldBorder,
                    width: AppSizes.pinDotRing,
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

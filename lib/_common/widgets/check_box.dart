part of '../common.dart';

/// Project checkbox. Replaces [Checkbox].
///
/// Use [CustomCheckBox]. Do not use [Checkbox]. [onTap] receives the next
/// value. While [isProcessing] is true, taps are ignored and the mark becomes
/// a [CustomProgressIndicator]. Semantics expose the checked state.
class CustomCheckBox extends StatelessWidget {
  final bool value;
  final bool isProcessing;
  final CustomCheckBoxOptions options;
  final ValueChanged<bool> onTap;

  const CustomCheckBox({
    super.key,
    required this.value,
    this.isProcessing = false,
    this.options = const CustomCheckBoxOptions(),
    required this.onTap,
  });

  void _onPressedHandler() {
    if (isProcessing) return;
    onTap(!value);
  }

  BoxDecoration _borderDecoration() {
    return BoxDecoration(
      borderRadius: BorderRadius.circular(options.borderRadius),
      border: Border.all(
        color: options.borderColor ?? PaletteColors.checkboxBorder(),
        width: options.borderWidth,
      ),
    );
  }

  Widget _buildCheckbox() {
    if (isProcessing) {
      return Container(
        key: const ValueKey('isProcessing'),
        decoration: _borderDecoration(),
        child: Center(
          child: CustomProgressIndicator.simple(
            size: 10.0,
            color: options.tappedColor ?? PaletteColors.checkboxActive(),
          ),
        ),
      );
    }

    if (value) {
      return Container(
        key: const ValueKey('isTapped'),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(options.borderRadius),
          color: options.tappedColor ?? PaletteColors.checkboxActive(),
        ),
        child: Center(
          child: Icon(
            Icons.check,
            size: options.checkIconSize,
            color: options.checkColor ?? PaletteColors.checkboxCheck(),
          ),
        ),
      );
    }

    return Container(
      key: const ValueKey('!isTapped'),
      decoration: _borderDecoration(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      checked: value,
      enabled: !isProcessing,
      child: InkWell(
        onTap: _onPressedHandler,
        borderRadius: BorderRadius.circular(options.borderRadius),
        child: Ink(
          height: options.size,
          width: options.size,
          padding: options.padding,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: _buildCheckbox(),
          ),
        ),
      ),
    );
  }
}

/// Paint size and colors for [CustomCheckBox].
///
/// The hit target is the painted box ([size] plus [padding]), which defaults
/// to 24 px. Raise one of those when the control sits alone and needs a
/// larger target.
class CustomCheckBoxOptions {
  final double size;
  final EdgeInsets padding;
  final double borderRadius;
  final double borderWidth;
  final double checkIconSize;
  final Color? tappedColor;
  final Color? borderColor;
  final Color? checkColor;

  const CustomCheckBoxOptions({
    this.size = 24.0,
    this.padding = const EdgeInsets.all(2.0),
    this.borderRadius = 4.0,
    this.borderWidth = 2.0,
    this.checkIconSize = 14.0,
    this.tappedColor,
    this.borderColor,
    this.checkColor,
  });
}
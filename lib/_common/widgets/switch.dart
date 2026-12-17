part of '../common.dart';

/// Project switch. Replaces [Switch].
///
/// Use [CustomSwitch]. Do not use [Switch]. The Material switch is scaled into
/// [size] (32 by 18 by default) and the track outline is forced to the palette
/// color, so the control does not pick up the theme's default outline.
class CustomSwitch extends StatelessWidget {
  final bool value;
  final Size size;
  final ValueChanged<bool> onChanged;

  const CustomSwitch({
    super.key,
    required this.value,
    this.size = const Size(32.0, 18.0),
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: size.height,
      width: size.width,
      child: FittedBox(
        fit: BoxFit.cover,
        child: Switch(
          value: value,
          onChanged: onChanged,
          activeThumbColor: PaletteColors.switchActiveThumb(),
          activeTrackColor: PaletteColors.switchActiveBG(),
          inactiveThumbColor: PaletteColors.switchInactiveThumb(),
          inactiveTrackColor: PaletteColors.switchInactiveBG(),
          thumbIcon: WidgetStateProperty.all(null),
          trackOutlineColor: WidgetStateProperty.resolveWith<Color?>((states) {
            if (states.contains(WidgetState.selected)) {
              return PaletteColors.switchActiveBG();
            }

            return PaletteColors.switchInactiveBG();
          }),
          trackOutlineWidth: WidgetStateProperty.all(0.0),
          padding: EdgeInsets.zero,
        ),
      ),
    );
  }
}

---
name: sandbox-a11y
description: Use when implementing or reviewing accessibility in sandbox_flutter — tap target sizes, text contrast in the light and dark palettes, Semantics for custom gesture widgets, locked text scale 1.0, form errors, and reduced motion. Triggers on CustomCheckBox, CustomSwitch, GestureDetector, InkWell, Semantics, contrast, textScaler.
---

# Accessibility in sandbox_flutter

The design system already meets most of the floor: 56 px buttons, a checked
light/dark palette, and 16 px body text. Preserve those properties when adding
UI, and fix the gaps that custom widgets introduce.

## Touch targets

- Default hit area is 48×48 logical px. Minimum hit area is 20×20. Use 48
  unless the design or an existing widget already uses a smaller hit area.
  A hit area smaller than 20 is not allowed. The generic 40px default does
  not replace this project rule. Defaults already meet 48:
  `SizeConstants.defaultButtonHeight` 56, icon button 48
  (`CustomButton.icon`), switch 52×32.
- `CustomButton` sets `tapTargetSize: MaterialTapTargetSize.shrinkWrap`; if you
  shrink a button below 48 tall, wrap it so the tappable area stays >= 48
  unless the design names a smaller hit area. Never go below 20.
- `CustomCheckBox` hit target defaults to 24 px (`size` plus `padding`), which
  is above the 20 minimum. `CustomSwitch` is gesture-driven. When the control
  sits in a labeled row, give the row a generous `InkWell`/`GestureDetector`
  area and keep a 12–16 px gap between the control and its label so both are
  easy to hit. Raise a lone checkbox toward 48 when it is the only target.
- Do not attach destructive actions to drag-only gestures without a visible
  alternative.

## Contrast

- Body text >= 4.5:1, large text (>= 18 px), icons, and essential graphics
  >= 3:1.
- Light: text `#1A2420` on scaffold `#F3F6F4`; secondary via `text75()` /
  `text50()`. Dark: text `#FFFFFF` on `#101614`; `text50()` is for
  non-essential metadata only — never for the only copy of a value.
- Primary button: white label on `#146C3E` (~5.6:1) — safe. Do not put green
  text on the dark scaffold at full saturation for small copy.
- Error red differs by theme (`#C5363A` light, `#F85558` dark); use
  `PaletteColors.textRed()` so contrast holds in both.
- Never encode state in color alone: pair success/warning with an icon
  (`success.svg`, `alert-triangle.svg`, `info.svg`) and text, and keep the shape
  difference on selected/unselected tabs.

## Semantics

- Custom tap surfaces (containers with `GestureDetector`/`InkWell`) need an
  accessible name and role:
  `Semantics(button: true, label: 'x'.tr(), child: ...)`.
- Decorative SVGs get `ExcludeSemantics` (or `SvgPicture` without semantics);
  meaningful images get a label from copy, not the file name.
- Do not duplicate semantics: `CustomButton` renders a `TextButton`, so the
  label already exists — don't wrap it in another `Semantics(button: true)`.
- Inputs: `CustomTextInputField` takes `labelText`/`hintText`; the theme sets
  `errorMaxLines: 3` and `helperMaxLines: 3`. A field must have a persistent
  label, not a placeholder that disappears on focus.
- Announce async results through `InAppNotificationProvider` (it is read by the
  screen reader as live content) rather than changing text silently.

## Text scaling and density

- Text scale is locked at 1.0. `FlutterApp` sets
  `textScaler: TextScaler.linear(1.0)`. Do not enable system scaling or
  Dynamic Type, and do not lay out for 1.3× or 2.0× type.
- Text lives in `CustomText` with `maxLines`. Avoid clipping long copy in a
  fixed-height box; wrap or raise `maxLines` instead.
- Russian strings are longer: check buttons, tabs, and chips with `ru.json`
  at scale 1.0.

## Motion

- Respect reduced motion:
  `MediaQuery.disableAnimationsOf(context)` (or
  `MediaQuery.of(context).disableAnimations`) — skip decorative entrances and
  use a jump/instant state change; keep essential progress indicators.
- Keep animation durations within `OtherConstants.defaultAnimationDuration`
  (300 ms); flashing or auto-advancing content needs a pause control.

## Review checklist

- Keyboard/focus: every actionable element reachable by keyboard on web/tablet,
  with a visible focus state (do not rely on the ripple alone).
- Forms: errors are text + color, associated with the field, and not only shown
  on submit.
- Screen reader pass: header, fields, toggles, list items announce state
  ("checked", "disabled", "selected") without repeating the label.

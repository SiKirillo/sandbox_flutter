---
name: sandbox-design-tokens
description: Use when adding or changing colors, text styles, spacing, radii, component sizes, or animation timings in sandbox_flutter. Routes every visual value through PaletteColors, TextTypography, SizeConstants, OtherConstants and keeps light/dark parity. Triggers on hardcoded Color, TextStyle, EdgeInsets, BorderRadius, Duration, ThemeData, themes.dart, dark.dart, light.dart.
---

# Design tokens in sandbox_flutter

The visual language is centralized. A new screen may compose tokens; it must not
invent them. Before writing any style value, find the token that already owns it.

## Where tokens live

| Concern | Source |
| --- | --- |
| Semantic colors | `lib/constants/colors/app_palette.dart` (`PaletteColors`) |
| Raw palette | `lib/constants/colors/light.dart`, `dark.dart` |
| Theme + text styles | `lib/constants/themes.dart` (`ThemeConstants`, `TextTypography`) |
| Sizes and breakpoints | `lib/constants/sizes.dart` (`SizeConstants`) |
| Durations and physics | `lib/constants/other.dart` (`OtherConstants`) |
| Asset paths | `lib/constants/images.dart` (`ImageConstants`) |

All of these are `part` files of `lib/_common/common.dart`. Do not import them
directly from a feature; the feature imports its own `*.dart` barrel or
`_common/common.dart`, matching the existing pattern.

## Colors

- Use `PaletteColors.text()`, `text75()`, `text50()`, `scaffold()`,
  `scaffoldAlternative` via `card()`, `dialog()`, `divider()`, `button(variant)`,
  `buttonContent(variant)`, `textField*`, `navBar*`, `textRed/Green/Orange`.
- Never write `Color(0xFF...)` inside `lib/features/**` or `lib/_common/widgets/**`.
  If a role is missing, add a semantic accessor to `PaletteColors` that resolves
  `_isDark ? dark.x : light.x`, and add the raw value to both palette classes.
- Where an API already accepts a brightness (see `PaletteColors.button(variant,
  brightness:)`), pass `Theme.of(context).brightness` so the color follows the
  widget's theme instead of the global provider.
- Do not use `Colors.white` / `Colors.black` for surfaces or body text. They are
  acceptable only over media (camera/scanner overlays), and the existing
  scanner tokens should be preferred even there.
- Dark mode is a parity requirement, not an afterthought: a new token lands in
  `_LightPaletteColors` and `_DarkPaletteColors` in the same change, and the
  dark value must keep body text at 4.5:1 against `dark.scaffold` (#101614).

## Typography

- Use `TextTypography.{weight}{size}()`: `semiBold40/36/32/28/24/20/16/14/12`,
  `medium32/20/18/16/14/12/10`, `regular16/14/12/10`.
- Do not invent sizes (13, 15, 17) or intermediate weights. If a new step is
  truly required, add it to `TextTypography` with a computed `height` ratio,
  then use it everywhere.
- Line heights are already baked in (`height: 20 / 16` and so on). Override
  only `color` via `copyWith(color: ...)`; use `.copyWith(height: 1.0)` only
  inside fixed-height controls, as `CustomButton` does.
- The styles resolve color from `locator<ThemeProvider>()`. In a context where
  the widget's own theme must win, pass an explicit color.
- Long copy: `CustomText` supports `maxLines` and `isVerticalCentered`. Pick a
  maxLines instead of letting text overflow a fixed-height box.

## Spacing and geometry

- Spacing rhythm is 4/8: 4, 8, 12, 16, 24, 32, 48 are the values in use.
- Component sizes come from `SizeConstants`: button height 56, icon button 24,
  app bar 64, navigation bar 58, text input paddings.
- Radii in use: 12 (buttons), 16 (inputs), 48 (round icon buttons).
- Do not add a `SizedBox(height: 10)` or `padding: 18`; round to the scale or
  reuse an existing padding constant.

## Motion

- `OtherConstants.defaultAnimationDuration` (300 ms) and
  `defaultDelayDuration` (50 ms) are the defaults; `defaultScrollPhysics` is
  `BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics())`.
- Entrances use ease-out, exits ease-in, exits at 60–70% of entrance duration.
  Stagger list items by 30–50 ms using `defaultDelayDuration`.
- A one-off `Duration(milliseconds: 180)` is allowed for small state changes
  (150–300 ms band) but must not be copy-pasted as a new magic number; if it
  repeats, promote it to `OtherConstants`.

## Theme changes

When a new theme key is needed, add it in **both** `_lightTheme` and `_darkTheme`
in `themes.dart` and mirror it in the `ColorScheme.fromSeed(...).copyWith(...)`
block. Keep `scaffoldBackgroundColor` and `canvasColor` derived from the palette,
not from `ThemeData` defaults.

`ThemeConstants.light`/`dark` use `ThemeData.lerp(..., 1.0)` plus a
`pageTransitionsTheme` that disables Android snapshotting because of the
Material ripple bug in transitions. Do not remove it as "cleanup".

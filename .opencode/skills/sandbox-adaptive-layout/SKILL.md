---
name: sandbox-adaptive-layout
description: Use when a sandbox_flutter screen must adapt across phone, tablet, landscape, and web, or handle safe areas, keyboard insets, orientation, and long lists. Covers SizeConstants breakpoints, ResponsiveWrapper, ScaffoldWrapper options, and scroll containers.
---

# Adaptive layout in sandbox_flutter

The project has one breakpoint system and one wrapper for it. Use them instead of
ad-hoc `MediaQuery` checks.

## Breakpoints

`lib/constants/sizes.dart` (`SizeConstants`):

| Helper | Condition | Constant |
| --- | --- | --- |
| `isMobile(context:)` | width < 540 | `defaultTabletDeviceSize` |
| `isTablet(context:)` | width >= 540 | |
| `isTabletPortrait(context:)` | tablet + portrait | |
| `isTabletLandscape(context:)` | tablet + landscape | |
| `isWeb(context:)` | width >= 850 | `defaultWebDeviceSize` |

`defaultSmallDeviceSize` is 375 — the narrowest phone width the layouts are
expected to survive.

Call these inside `build` (they read `MediaQuery.sizeOf`), never cache them in a
field.

## ResponsiveWrapper

`lib/_common/widgets/wrappers/responsive_wrapper.dart` selects a variant and
applies side padding:

```dart
ResponsiveWrapper(
  mobile: MobileView(),
  tabletPortrait: TabletView(),
  tabletLandscape: TabletView(wide: true),
  web: WebView(),
  child: ..., // mobile is required
)
```

- `isResponsive: true` (default) adds horizontal padding from
  `ResponsiveWrapper.responsivePadding(context)`: 0% on phone, 24% on tablet,
  32% on web.
- A variant falls back: web → tablet → mobile, tabletLandscape/Portrait →
  tablet → mobile. Set only the variants that genuinely differ.
- `ResponsiveWrapper.responsiveSize(context, mobileSize, tabletSize:, webSize:)`
  scales a single dimension (icon, card height) without branching the tree.

## Screen chrome

- `ScaffoldWrapper` owns app bar, background, padding, and safe area. Example
  from the gallery: `ScaffoldWrapperOptions(contentPadding: EdgeInsets.fromLTRB(24, 8, 24, 24), safeArea: [SafeAreaType.bottom])`.
- `CustomAppBar` height is `SizeConstants.defaultAppBarSize` (64). Bottom
  navigation is 58. Reserve that space; do not hand-roll a second header.
- Keep key content and actions at least 16–24 logical px from edges and clear of
  notches, home indicator, and the 64/58 chrome.

## Keyboard and text fields

- Forms must be scrollable; `CustomTextInputField` does not scroll the page for
  you. Put the form in a scroll view and let `Scaffold.resizeToAvoidBottomInset`
  (default true) handle the inset.
- For a field pinned above the keyboard, use
  `MediaQuery.viewInsetsOf(context).bottom`, not a fixed offset.
- `analysis_options.yaml` disables `use_build_context_synchronously`; that is not
  permission to use a stale context after `await`. Re-read `mounted` and
  `context` explicitly.

## Orientation and special screens

- Camera/scanner screens already depend on `native_device_orientation`; when
  editing `lib/features/camera/**`, respect the existing orientation mapping
  instead of adding another listener.
- Tablet landscape usually needs a two-pane or a wider content column, not a
  stretched phone layout. Split with `Row`/`Flex` and cap the text measure at
  65–75 characters.

## Lists and overflow

- Reuse `CustomListViewBuilder`, `CustomListViewGroupedBuilder`,
  `CustomListViewAnimatedBuilder`, `CustomPullToRefreshIndicator` before
  writing a raw `ListView`.
- Never place a long localized string in a fixed-height box without `maxLines`;
  Russian copy runs ~20–30% longer than English.
- Check the 320–375 px width and a 1.3× text scale mentally while writing; the
  layout must not clip or produce a one-word orphan line.

---
name: sandbox-platform-ui
description: Use when building or changing Flutter screens and widgets in sandbox_flutter for Android and iOS — Material 3 vs Cupertino behavior, project widget wrappers, dialogs and bottom sheets, back navigation, permissions, and localized copy. Triggers on lib/features/*/presentation/**, CustomButton, CustomAppBar, ScaffoldWrapper, showDialog, Info.plist, permission_handler.
---

# Platform UI in sandbox_flutter

One codebase, two platforms, one design language. The app uses Google Sans (body) and Space Mono (labels),
Material 3 theming, and a custom widget layer on top of Material. Platform
differences are behavioral, not a second visual style.

## Compose from the project layer first

Before writing a raw Material widget, check `lib/_common/widgets/`:

| Need | Use |
| --- | --- |
| Screen scaffold | `ScaffoldWrapper` + `ScaffoldWrapperOptions` |
| Header | `CustomAppBar` (+ `CustomAppBarOptions`) |
| Button | `CustomButton` (`filled` / `bordered` / `icon` / `text`, `CustomButtonVariant.primary|secondary|warning`) |
| Text | `CustomText` |
| Inputs | `CustomTextInputField`, `CustomSearchInputField`, `CustomOtpCodeInputField` |
| Toggle | `CustomSwitch`, `CustomCheckBox` |
| Lists | `CustomListViewBuilder`, `CustomListTile`, `CustomDivider`, `CustomExpansionTile` |
| Sheets/dialogs | `AppRouter` + `InAppDialogsProvider().showDialogCustom(...)` with `CustomActionDialog` |
| Toasts / notices | `InAppToastProvider`, `InAppNotificationProvider` |
| Images | `CustomNetworkImage`; SVG via `SvgPicture.asset(ImageConstants.x)` |

New widgets follow the same shape: a `part` of the feature barrel, styling pulled
from tokens, no hardcoded colors.

## Material vs Cupertino

- Theming is Material 3 (`useMaterial3` default). Do not switch a screen to
  Cupertino widgets for a "more iOS" look; the palette, type, and 56 px buttons
  are shared.
- Branch behavior, not appearance, on
  `Theme.of(context).platform` / `defaultTargetPlatform`:
  iOS swipe-back, Android system back, platform-specific permission prompts,
  share sheets, date pickers.
- `ThemeConstants` pins `ZoomPageTransitionsBuilder` for Android with
  `allowEnterRouteSnapshotting: false` to work around a ripple/snapshot bug.
  Keep it.
- iOS expects edge-swipe back. If a screen replaces the standard route, verify
  the gesture still works (`lib/_common/widgets/swipeable_page_route.dart`
  exists for this).

## Navigation

- Routes are declared in `lib/constants/router.dart`; navigate through
  `AppRouter` (`AppRouter.configs.push/pop`, go_router), never by constructing
  `MaterialPageRoute` inline in a feature.
- Android back is handled with `PopScope` when a screen must intercept it;
  confirm-dialogs use `InAppDialogsProvider`.

## Dialogs, sheets, chrome

- Dialogs/sheets use `PaletteColors.dialog()` (white in light, #1A221E in dark)
  and `surfaceTintColor: transparent`; the theme already sets this — do not
  override with `Colors.white`.
- Bottom sheets are `ScaffoldWrapper`-independent; they still read tokens.
- App bar is 64 tall, bottom nav 58, buttons 56. A screen that adds its own
  header must reserve that space.

## Permissions and platform config

- Runtime permissions go through `permission_handler` via the existing
  `PermissionService`; never call plugins directly from a widget.
- iOS usage strings live in `ios/Runner/Info.plist`; a new capability needs its
  key added there at the same time as the Dart flow (camera, photos, health,
  notifications, location already exist as examples).
- Android manifest/permissions under `android/app/src/main/AndroidManifest.xml`;
  keep min/target SDK changes out of UI work.
- Deep links go through `DeepLinkService` / `AppRouter`, not manual URI parsing
  in a screen.

## Copy and icons

- All user-facing text goes through easy_localization: `'feature.key'.tr()`.
  Add the key to **both** `assets/translations/en.json` and `ru.json`; the repo
  currently has zero hardcoded `Text('...')` strings — keep it that way.
- Use the SVG icon set in `assets/icons/` through `ImageConstants`. Do not mix
  `Icons.*` with the custom set at the same hierarchy level, and never use emoji
  as an icon.
- Mirror right-to-left-sensitive layout only where the project already does; do
  not introduce a second localization mechanism.

## UI check scope

When matching a mockup or rechecking a screen, capture one screen state
at a time. One capture closes every visual row visible on that state; each
row still gets its own verdict. After a fix, recapture only that state and
rows the change touched. A shared `_common` widget or token change reopens
every screen that uses it. A local screen fix does not reopen the rest of
the app. The shot list lives in `docs/specs/<feature>/spec.md`, or in
`contract.md` on a light mockup change. If only `.agent/<feature>/` exists,
copy it into `docs/specs/<feature>/` first. The shot list covers every
Controls-table row. Visual rows use the mockup checklist. Action rows need
an observed Given/When/Then result. Full-app capture stays at the opening
inventory and the first `ui-qa` walk.

`ui-qa` writes `qa-progress.md` in one `qa/` folder next to its own
captures. After a stop or restart, resume from the first open row. Skip a
closed row only when that ledger has `ui-qa`'s own capture for it. An
interrupted pass has no verdict until every required shot-list row is
closed. After a UI or mockup change, keep the ledger and reopen only the
rows whose UI files, frame, screen CSS, shared mockup layer, assets, or
spec row changed. If a part cannot be hashed on its own, reopen every row.
On Windows, capture with on-device `screencap` and `adb pull`.

## Non-goals

- Do not restyle shared widgets for one screen; extend
  `CustomButtonOptions`/`ScaffoldWrapperOptions` instead.
- Do not add a parallel theme, second font, or per-platform palette.

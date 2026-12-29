# agents.md

Project map for developers and AI coding assistants.

## Project Overview

**sandbox_flutter** — Flutter sandbox for widgets and practices: a shared `_common` toolkit (UI, DI, networking, storage, logging) plus demo, camera/QR, and Health Connect modules. Ported from `sandbox_flutter_new`.

- Package: `sandbox_flutter` · display name `EnvironmentConstants.appName` (`Flutter Sandbox`)
- API placeholder: `EnvironmentConstants.appAPI` in `lib/constants/environment.dart` (not a real backend)
- Flutter **3.47.9** · Dart SDK `>=3.13.0 <4.0.0`
- Version format in `pubspec.yaml`: name `AA.BB.CC`, code `+AABBCCVV` (current `1.0.0+1000001`)
- Material 3, fonts Google Sans (body/display) + Space Mono (labels/codes) under `assets/fonts/`
- Phone is portrait-only; tablet also allows landscape (`DeviceService.orientations` in `ScreenBuilder`)
- No git submodules. Firebase init in `main.dart` is commented out — do not assume Crashlytics, Remote Config, or FCM are live
- Signing fingerprints in `EnvironmentConstants` are mocks. Replace them before a real release. Android release builds call `SigningCertificateService` after the first frame and `exit(0)` when the signature is invalid

## Setup & Build

```bash
flutter pub get
flutter run
flutter analyze
dart format lib test
flutter test
```

Translations: `assets/translations/en.json`, `ru.json` · runtime path `assets/translations`.

Icons: `assets/icons/` (and `assets/icons/_common/`) via `ImageConstants` (`lib/constants/images.dart`).

Android/iOS have no Gradle product flavors. `FlavorMode` (`dev`, `stable`, `staging`, `prod`) is inferred from the package name suffix in `DeviceService.getFlavorMode()`. `BuildMode` follows `kDebugMode` / `kProfileMode` / release. Non-prod builds show `DevBuildVersionPlaceholder`. Experimental UI (logger button) shows when `DeviceService.showExperimentalFeatures` is true (dev and stable).

## Repository Layout

| Path | Role |
|------|------|
| `lib/main.dart` | Startup, root BLoC/Provider tree, `FlutterApp` |
| `lib/_common/common.dart` | Umbrella library. Almost all shared code is `part` / `part of` this file |
| `lib/_common/injection_container.dart` | GetIt registration (`initLocator` → `_initCommon`) — a part of `common.dart` |
| `lib/_common/widgets/` | Shared UI. Prefer these over raw Material widgets |
| `lib/_common/services/` | Device, permissions, location, deep links, offline outbox, in-app chrome, logger, Firebase stubs |
| `lib/_common/_features/` | App-level bloc, repository, splash |
| `lib/constants/` | Theme, palette, sizes, router, environment, failures — parts of `common.dart` |
| `lib/features/<feature>/` | Feature modules. Each has a `<feature>.dart` barrel |
| `lib/features/screen_builder.dart` | Auth-status navigation — a part of `common.dart` |
| `assets/` | Icons, Google Sans / Space Mono, translations |
| `.opencode/skills/` | Design, layout, platform UI, and a11y skills. Read them in every agent session; opencode loads them automatically, other sessions open the files by path |
| `test/` | Small unit/widget tests (`demo_auth_repository_test`, `health_import_models_test`, `permission_result_test`, `widget_test`) |

There is no `.cursor/rules/` directory. Conventions live here and in `.opencode/skills/`. Agent workflow (skills, subagents, model routing) comes from the user's `custom-ai-settings` install. When this file and a generic skill disagree, this file wins for sandbox_flutter.

## Key Entry Points

| File | Purpose |
|------|---------|
| `lib/main.dart` | `runZonedGuarded` → `_init()` → `EasyLocalization` → `FlutterApp` |
| `lib/_common/injection_container.dart` | `locator` (`GetIt.instance`) and `initLocator()` |
| `lib/constants/router.dart` | `AppRouter` (`go_router`) and guarded `AppNavigation` |
| `lib/features/screen_builder.dart` | `AppBloc` status → onboarding / home / login |
| `lib/features/demo/presentation/screens/home_screen.dart` | Demo home after login |
| `lib/features/demo/presentation/screens/widget_gallery_screen.dart` | Gallery of shared widgets |

`_init()` order: binding and portrait lock → `initLocator()` → `DeviceService`, `CustomPreferencesDatasource`, `CustomHiveStorage` → `LoggerService` → `NetworkProvider` + `CustomRemoteDatasource` → `EasyLocalization` + `LocaleProvider` → `ThemeProvider` → in-app dialog/overlay keys. Token refresh and logout hooks on `CustomRemoteDatasource.init` are commented out.

## Architecture

- **Layers:** feature-first. Domain entities and repositories live under `features/<feature>/domain/`. Presentation (screens, widgets, blocs) under `presentation/`. A service that belongs to one feature stays at that feature root (`features/health/services/`). Cross-feature infra stays in `_common/`.
- **State:** `flutter_bloc`. Global blocs are registered in GetIt and provided with `BlocProvider.value` in `FlutterApp` (`AppBloc`, `CameraBloc`, `ScannerBloc`). ChangeNotifiers (`ThemeProvider`, `NetworkProvider`, `LocaleProvider`, in-app providers) use `ChangeNotifierProvider.value`.
- **DI:** `locator<T>()` — not a second GetIt instance. Register new app-wide types in `_initCommon()`.
- **Remote:** `CustomRemoteDatasource` + Dio (`lib/_common/entities/remote_datasource_entity.dart`). Timeouts are 90s. `LoggerService.talkerDio` is attached in `init`. Check `locator<NetworkProvider>()` before treating a call as online; `NetworkGuard` / `OfflineSyncPolicy` encode that check.
- **Local:** Hive CE via `CustomHiveStorage`, preferences via `CustomPreferencesDatasource` / `AbstractSharedPreferencesDatasource`, secrets via `flutter_secure_storage` (`secure_datasource_entity.dart`).
- **Offline writes:** `OfflineMutationRunner` applies local state, enqueues a `PendingOperation` in `OutboxRepository`, and flushes only when `OfflineSyncPolicy` allows it. `SyncFlushDelegate` is optional — do not invent a second outbox.
- **Errors:** repositories return `dartz.Either<Failure, T>`. Failure types live in `lib/constants/failures.dart` (`CommonFailure`, `NetworkFailure`, `HttpFailure`, biometric failures). `Failure.log()` writes through `LoggerService`. Surface failures with `InAppNotificationProvider` (warning/error) or a BLoC state, not with a raw `SnackBar`.
- **Logging:** only `LoggerService.logInfo` / `logError` / `logWarning` / `logTrace` / `logSuccess`. Do not add `print`, `debugPrint`, `log()`, or a second `Talker`. The one `debugPrint` in `main.dart` is the release signature check.
- **i18n:** `easy_localization`. Every user-facing string is `'key'.tr()` (or `tr(namedArgs: …)`). Add the key to both `en.json` and `ru.json` in the same change. App languages are `en` and `ru`. English is the default and the fallback. Locale keys use the `safe+` prefix so logout does not wipe the saved language. The Account profile and the embedded Account sign-in gate show the language card. `EasyLocalization.logger.enableBuildModes` is empty on purpose.
- **Navigation:** declare routes in `AppRouter` (`lib/constants/router.dart`). Push and go through `AppNavigation`, which uses the GetIt `RouteTracker` singleton so a double tap cannot stack the same route. Page transitions use `AppRouter.defaultSwipeablePageBuilder` (`SwipeablePage`, edge swipe, disabled on web). `GoRouter.optionURLReflectsImperativeAPIs` is true.
- **Barrels:** `common.dart` and each feature `*.dart` use `part` / `part of`. A new file is invisible until both sides are wired: `part 'relative/file.dart';` in the barrel and `part of 'barrel.dart';` (or `part of '../_common/common.dart';`) in the file. Do not import a `part` file directly. Feature barrels import `common.dart` plus the few standalone libraries that are not parts (`logger_service.dart`, in-app providers). `LoggerService` is its own library and has its own parts (`logger_screen.dart`, observers).
- **Context after await:** `analysis_options.yaml` sets `use_build_context_synchronously: false` and ignores `unnecessary_library_name`. That is not permission to use a `BuildContext` or `mounted` State after `await` without a check. `camel_case_types` is off so existing types like `Init_AppEvent` stay valid — match the local event naming, do not rename it in passing.

## Features

| Feature | Purpose |
|---------|---------|
| `demo/` | Onboarding, login, registration, home, widget gallery. Accounts are local (`DemoAuthRepository`): passwords stored as SHA-256 hex in preferences, never plaintext. Guest session is a marker, not a server user |
| `camera/` | Photo capture (`camera`), QR/barcode scan (`mobile_scanner`), preview, manual barcode sheet. `CameraBloc` / `ScannerBloc` are global |
| `health/` | Health Connect / HealthKit read + import models (`health` package) and `HealthConnectScreen` |

Demo auth is not production auth. `AppRepository` / `AppBloc` only move `AppStatus`. Do not bolt a real token refresh onto the commented hooks in `main.dart` unless that work is requested.

## Navigation

`AppRouter.configs` initial location is `/` (`SplashScreen`). `ScreenBuilder` listens to `AppBloc.status`:

| Status | Destination |
|--------|-------------|
| `welcome` | `/onboarding` |
| `loggedIn` | `/home` |
| `loggedOut` | `/account` |
| `splash` | stays on `/` until init finishes |

Other routes (all `static const routePath` on the screen):

- `/register` — registration
- `/widgets` — widget gallery
- `/account` — account session and sign-in
- `/camera` — camera (`extra`: `CameraSettingsOptions`)
- `/camera/preview` — preview (`extra`: `CameraPreviewEntity`)
- `/scanner` — scanner (`extra`: `ScannerSettingsOptions`)
- `/health-connect` — Health Connect
- `/logger` — Talker screen (experimental)

`/onboarding`, `/login`, and `/home` disable swipe-back (`canSwipe: false`).

## Design and mockups

OpenDesign owns design and mockups for this project. Figma is not used: do not look for Figma files, a Figma MCP, or Figma plugin skills here.

Read a mockup through the OpenDesign MCP while the OpenDesign app is running, or from exported PNG/HTML/PDF frames. If the MCP is unavailable, ask to start OpenDesign or export the frames. Do not read the OpenDesign app's internal files.

Capture one screen state at a time. Name the file after that state. One capture closes every visual row visible on that state; each row still gets its own verdict. Keep only ledger captures, one result frame per device action, and three frames per motion row. Take one UI dump per screen state, or after a miss. After a fix, recapture only that state and anything the change touched: its other states, a shared `_common` widget or token if those changed, and screens that use the changed widget, route, or session. The recapture, reopen, and mockup acceptance rules in this file do not apply to edits covered by "Same-value substitution" in `~/.cursor/rules/mobile-delivery.md`. Recheck a previously accepted element only when the new change affects it. Do not re-walk Home, Widgets, Account, camera, and scanner after every pinpoint fix. Hard work keeps the contract in `docs/specs/<feature>/spec.md`; a light mockup change keeps it in `docs/specs/<feature>/contract.md`. Freeze the closed shot list there before capture. If only `.agent/<feature>/spec.md` or `contract.md` exists, copy it into `docs/specs/<feature>/` first. Keep `docs/specs/` and `ui-review/` gitignored. Every Controls-table row and numbered action requirement needs a shot-list id. Mark each row `visual` or `action`. A visual row is a mockup checklist. An action row records Given/When/Then and the observed result; a still does not close it. If a required state cannot be opened, keep it blocked or mark it deferred in the spec. The UI row map lists every id with full file paths. Full-app capture stays at the opening inventory and the first `ui-qa` walk of a board. After that, hand off when every required shot-list row is green and its capture is newer than the last edit that touched it.

`ui-qa` writes `qa-progress.md` in one `qa/` folder next to its own captures. After a stop or restart, resume from the first open row. Skip a closed row only when that ledger has `ui-qa`'s own capture for it. An interrupted pass has no verdict until every required shot-list row is closed. After a UI or mockup change, keep the ledger and reopen only the rows whose UI files, frame, screen CSS, shared mockup layer, assets, or spec row changed. Shared tokens, chrome, `_common` widgets, router, session, or l10n reopen every dependent row. If a part cannot be hashed on its own, or a row map is missing, reopen every row. `ui-match` writes `docs/specs/<feature>/mockup-fingerprint.md` and the UI row map; `ui-qa` writes the ledger; `ui-review` is built from passing `ui-qa` captures. A visual pass does not close action requirements.

On this Windows host, capture the phone with `adb -s d7e0913f0521 shell screencap -p /sdcard/ui-match.png` and `adb -s d7e0913f0521 pull`. Do not redirect `adb exec-out` through PowerShell `>`. Record the device logical size against the mockup 393×852 viewport.

## Design system

No hardcoded `Color`, font size, radius, or duration in `lib/features/**` or `lib/_common/widgets/**`.

| Concern | Source |
|---------|--------|
| Semantic colors | `PaletteColors.*()` in `lib/constants/colors/app_palette.dart` |
| Raw light/dark values | `lib/constants/colors/light.dart`, `dark.dart` |
| Theme and type | `ThemeConstants.light` / `.dark`, `TextTypography` in `lib/constants/themes.dart` |
| Heights and breakpoints | `SizeConstants` in `lib/constants/sizes.dart` |
| Motion and scroll | `OtherConstants` in `lib/constants/other.dart` — 300 ms animation, 50 ms delay, bouncing scroll |
| Icons | `ImageConstants` |

Breakpoints: mobile `< 540`, tablet `>= 540`, web `>= 850`. Narrowest expected phone width is `375`. Use `SizeConstants.isMobile` / `isTablet` / `isWeb` inside `build`. For a screen that switches layout, use `ResponsiveWrapper` rather than a one-off `MediaQuery` branch.

A new semantic color is added to **both** palettes in the same change, then exposed as a `PaletteColors` accessor (`_isDark ? dark.x : light.x`). Dark body text stays at least 4.5:1. Do not use `Colors.white` / `Colors.black` for surfaces or body text.

Shared widgets take styling from tokens. Feature-specific tweaks go through the existing `*Options` classes (`ScaffoldWrapperOptions`, `CustomAppBarOptions`, `CustomButtonOptions`, `CustomInputFieldOptions`, `DialogWrapperOptions`, and the list/checkbox/dropdown options). Do not fork a widget for one screen.

Prefer the wrappers: `ScaffoldWrapper`, `CustomAppBar`, `CustomButton`, `CustomText`, `CustomTextInputField`, `CustomSearchInputField`, `CustomOtpCodeInputField`, `CustomListViewBuilder`, `CustomSwitch`, `CustomCheckBox`. Buttons are 56 px tall, app bar 64, bottom nav 58, icon buttons at least 48. Default touch target is 48×48. Minimum touch target is 20×20. Use 48 unless the design or an existing widget already uses a smaller hit area. A hit area smaller than 20 is not allowed. The generic 40px default does not replace this project rule. A mockup board may still require 48×48 for that board. Pair color-coded success/warning/error with an icon and text (`ImageConstants`), not color alone.

`ThemeConstants` sets Android `ZoomPageTransitionsBuilder(allowEnterRouteSnapshotting: false)` on both light and dark. That works around a Material 3 ripple/snapshot bug. Do not remove it.

`FlutterApp` forces `textScaler: TextScaler.linear(1.0)`. Text scaling stays at 1. System text scaling and Dynamic Type are off. Do not raise the scaler, and do not lay out for 1.3× or 2.0× type. A tap on the background unfocuses the keyboard.

Dialogs and sheets go through `InAppDialogsProvider` and `CustomActionDialog` (`PaletteColors.dialog()`, `surfaceTintColor` already transparent). Toasts: `InAppToastProvider`. Banners: `InAppNotificationProvider`. Full-screen blocking: `InAppOverlayProvider`.

Runtime permissions go through `PermissionService` (`permission_handler`). A new capability needs the matching iOS usage string in `ios/Runner/Info.plist` and the Android manifest entry in the same change. Deep links go through `DeepLinkService` / `DeepLinkParser`, not ad-hoc URI parsing in a screen.

## Skills in this repo

`.opencode/skills/` — project skills for sandbox_flutter. Opencode sessions started in this folder load them automatically. Other agent sessions read the files by path. Restart the session after editing them.

| Skill | When |
|-------|------|
| `sandbox-design-tokens` | Colors, type, spacing, radii, motion |
| `sandbox-adaptive-layout` | Breakpoints, `ResponsiveWrapper`, safe area, keyboard, lists |
| `sandbox-platform-ui` | Wrappers, dialogs, navigation, permissions, localization, icons |
| `sandbox-a11y` | Tap targets, contrast, semantics, reduced motion |

## Meta

Match surrounding code style and keep the diff to the task. Shared behavior goes in `_common/` and is wired as a `part` of `common.dart`. Feature-only behavior stays in that feature barrel. Destructive git and shell commands need user approval. `flutter analyze` and `flutter test` are the checks before calling a change done. Mockup work also needs `ui-match`, `ui-qa`, and a fresh `ui-review/<feature>/`. If `flutter test` cannot start on this host, record `Tests: blocked`; that is not done. A blocked note from an earlier session is stale until a fresh `flutter test` in this turn fails.

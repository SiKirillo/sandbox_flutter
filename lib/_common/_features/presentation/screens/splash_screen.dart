part of '../../../common.dart';

/// Full-screen progress indicator at `/` while [AppStatus.splash] holds.
///
/// This screen does not navigate. [ScreenBuilder] leaves `/` when the status
/// changes. Keyboard resize is off so the indicator does not jump.
class SplashScreen extends StatelessWidget {
  static const routePath = '/';

  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ScaffoldWrapper(
      options: ScaffoldWrapperOptions(
        withKeyboardResize: false,
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: Container(
              color: PaletteColors.splashBG(),
            ),
          ),
          Center(
            child: CustomProgressIndicator(),
          ),
        ],
      ),
    );
  }
}

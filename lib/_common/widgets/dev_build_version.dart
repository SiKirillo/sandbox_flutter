part of '../common.dart';

/// Corner ribbon with the flavor and build label.
///
/// The root stack shows this when the flavor is not production. The text comes
/// from [DeviceService.getBuildPlaceholderLabel]. It is not a button.
class DevBuildVersionPlaceholder extends StatelessWidget {
  const DevBuildVersionPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: BannerPainter(
        message: locator<DeviceService>().getBuildPlaceholderLabel(),
        textDirection: Directionality.of(context),
        layoutDirection: Directionality.of(context),
        location: BannerLocation.bottomEnd,
      ),
    );
  }
}

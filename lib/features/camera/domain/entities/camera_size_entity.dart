part of '../../camera.dart';

class CameraSizeEntity {
  final double cameraViewHeight, cameraViewWidth;
  final double topOverlayHeight, bottomOverlayHeight;
  final double picturePreviewOverlayHeight;

  const CameraSizeEntity({
    required this.cameraViewHeight,
    required this.cameraViewWidth,
    required this.topOverlayHeight,
    required this.bottomOverlayHeight,
    required this.picturePreviewOverlayHeight,
  });

  factory CameraSizeEntity.calculate(
    double cameraAspectRatio,
    bool isPortrait,
    BuildContext context,
  ) {
    double calculateLongestSide(BuildContext context, bool isPortrait) {
      if (isPortrait) {
        return MediaQuery.sizeOf(context).longestSide -
            MediaQuery.viewPaddingOf(context).vertical;
      }

      return MediaQuery.sizeOf(context).longestSide -
          MediaQuery.viewPaddingOf(context).horizontal;
    }

    double calculateShortestSide(BuildContext context, bool isPortrait) {
      if (isPortrait) {
        return MediaQuery.sizeOf(context).shortestSide -
            MediaQuery.viewPaddingOf(context).horizontal;
      }

      return MediaQuery.sizeOf(context).shortestSide -
          MediaQuery.viewPaddingOf(context).vertical;
    }

    /// Mockup camera chrome: top 48, capture bar 92, review bar 94.
    final cameraTopOverlaySize = 48.0;
    final cameraBottomOverlaySize = 92.0;
    final picturePreviewOverlaySize = 118.0;
    final cameraViewHeight = math.max(
      0.0,
      calculateLongestSide(context, isPortrait) -
          cameraTopOverlaySize -
          cameraBottomOverlaySize,
    );
    final cameraViewWidth = calculateShortestSide(context, isPortrait);

    return CameraSizeEntity(
      cameraViewHeight: cameraViewHeight,
      cameraViewWidth: cameraViewWidth,
      topOverlayHeight: cameraTopOverlaySize,
      bottomOverlayHeight: cameraBottomOverlaySize,
      picturePreviewOverlayHeight: picturePreviewOverlaySize,
    );
  }
}

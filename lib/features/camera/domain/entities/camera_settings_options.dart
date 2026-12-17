part of '../../camera.dart';

final class CameraSettingsOptions {
  final double maxSizeMB;
  final int maxLongestPx, maxShortestPx;

  const CameraSettingsOptions({
    this.maxSizeMB = 3,
    this.maxLongestPx = 2016,
    this.maxShortestPx = 1512,
  });
}

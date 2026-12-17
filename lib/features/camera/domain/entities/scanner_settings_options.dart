part of '../../camera.dart';

enum ScannerType {
  one,
  many;
}

final class ScannerSettingsOptions {
  final ScannerType type;
  final List<BarcodeFormat> formats;
  final Function(Set<ScannedCodeEntity>)? onScanned;

  const ScannerSettingsOptions({
    this.type = ScannerType.one,
    this.formats = const <BarcodeFormat>[],
    this.onScanned,
  });
}

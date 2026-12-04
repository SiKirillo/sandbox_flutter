part of '../../camera.dart';

class ScannedCodeEntity {
  final String text;
  final BarcodeFormat? format;

  const ScannedCodeEntity({
    required this.text,
    this.format,
  });

  @override
  bool operator ==(Object other) {
    return identical(this, other) || other is ScannedCodeEntity && runtimeType == other.runtimeType && text == other.text;
  }

  @override
  int get hashCode => text.hashCode;
}

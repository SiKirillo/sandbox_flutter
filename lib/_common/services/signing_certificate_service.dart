part of '../common.dart';

/// Compares the Android signing certificate with [EnvironmentConstants].
///
/// Debug and profile skip the plugin and stay valid. A read error or an empty
/// signature is also reported as valid, with the failure on the result.
/// Only a non-empty signature missing from the allowlist is invalid. The
/// release startup check exits in that case.
final class SigningCertificateService {
  Future<bool> isSignatureValid(BuildMode buildMode) async {
    return (await inspect(buildMode)).isValid;
  }

  /// [raw] is the plugin value, [normalized] is the hex compared with the allowlist.
  /// Debug and profile skip the read and stay valid. A read error stays valid and is returned in [error].
  Future<({bool isValid, String? raw, String? normalized, String? error})> inspect(BuildMode buildMode) async {
    if (buildMode == BuildMode.debug || buildMode == BuildMode.profile) {
      return (isValid: true, raw: null, normalized: null, error: null);
    }

    try {
      final currentSignature = await AppIntegrityChecker.getsignature().timeout(Duration(seconds: 10));
      if (currentSignature == null || currentSignature.trim().isEmpty) {
        return (isValid: true, raw: currentSignature, normalized: null, error: null);
      }

      final normalized = _normalizeSignatureFromIntegrityChecker(currentSignature);
      if (normalized.isEmpty) {
        return (isValid: true, raw: currentSignature, normalized: normalized, error: null);
      }

      return (
        isValid: _allowedFingerprints().contains(normalized),
        raw: currentSignature,
        normalized: normalized,
        error: null,
      );
    } on Object catch (error) {
      return (isValid: true, raw: null, normalized: null, error: error.toString());
    }
  }

  bool validateCertificate(Uint8List bytes) {
    final sha256 = crypto.sha256.convert(bytes).toString().toUpperCase();
    return _allowedFingerprints().contains(sha256);
  }

  Set<String> _allowedFingerprints() => [
    /// Debug
    EnvironmentConstants.fingerprintDebugKey,
    /// Staging
    EnvironmentConstants.fingerprintStagingGooglePlayKey,
    /// Release
    EnvironmentConstants.fingerprintReleaseUploadKey,
    EnvironmentConstants.fingerprintReleaseGooglePlayKey,
  ].map((value) => _normalizeFingerprint(value)).toSet();

  String _normalizeFingerprint(String value) => value.replaceAll(':', '').trim().toUpperCase();

  String _normalizeSignatureFromIntegrityChecker(String value) {
    /// Android `Base64.DEFAULT` appends a newline. `base64Decode` rejects it,
    /// and the hex fingerprint was then compared to the raw Base64 text.
    final trimmed = value.trim();
    final normalized = _normalizeFingerprint(trimmed);
    if (normalized.isEmpty) {
      return '';
    }

    try {
      final decoded = base64Decode(trimmed);
      if (decoded.isEmpty) {
        return normalized;
      }

      return decoded.map((b) => b.toRadixString(16).padLeft(2, '0')).join().toUpperCase();
    } on FormatException {
      return normalized;
    }
  }
}

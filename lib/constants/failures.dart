part of '../_common/common.dart';

/// Generic failure for non-HTTP/non-network errors (e.g. validation, local logic).
final class CommonFailure extends Failure {
  const CommonFailure({
    required super.message,
    super.description,
  });
}

/// Failure when device has no internet (wifi/ethernet/mobile).
final class NetworkFailure extends Failure {
  NetworkFailure() : super(
    message: 'errors.other.no_internet'.tr(),
    description: null,
  );
}

/// HTTP/API failure; use [HttpFailure.get] to build from request/response/status.
final class HttpFailure extends Failure {
  final String? errorCode;

  const HttpFailure({
    required super.message,
    super.description,
    super.isIgnored,
    this.errorCode,
  });

  /// Builds [HttpFailure] from request/response; uses translations or [errorMessage] as fallback.
  static HttpFailure get({
    required String requestUrl,
    required String requestMethod,
    required int? statusCode,
    String? errorCode,
    String? errorMessage,
    String? comment,
  }) {
    final errorId = 'errors.http.$requestUrl.${requestMethod.toLowerCase()}.$statusCode${errorCode != null ? '.$errorCode' : ''}';
    final errorTranslation = errorId.tr();

    if (statusCode != null && statusCode >= 500) {
      String? message;

      if (statusCode <= 504) {
        message = 'errors.http.server_errors.$statusCode'.tr();
      }

      return HttpFailure(
        message: message ?? 'errors.http.server_errors.5xx'.tr(),
        errorCode: errorCode,
        description: comment,
      );
    }

    /// If there is no translation of the error
    if (errorId == errorTranslation) {
      return HttpFailure(
        message: errorMessage ?? 'errors.other.none'.tr(),
        description: comment,
      );
    }

    return HttpFailure(
      message: errorTranslation,
      errorCode: errorCode,
      description: comment,
    );
  }
}

/// Biometric auth failure reasons (e.g. too many attempts, canceled, unsupported).
enum BiometricFailureType {
  biometricToManyAttempts,
  biometricToManyAttemptsDelay,
  biometricCanceled,
  biometricIncorrect,
  biometricUnsupported,
  biometricBlocked,
  none,
}

/// Failure from biometric authentication (see [BiometricFailureType]).
final class BiometricFailure extends Failure {
  const BiometricFailure({
    required super.message,
    super.description,
  });
}

/// Maps a [BiometricFailureType] to a [BiometricFailure].
///
/// Every type currently returns the generic error string. Per-reason copy is
/// not implemented in [get].
extension BiometricFailureExtension<T> on BiometricFailureType {
  BiometricFailure get() {
    switch (this) {
      default:
        return BiometricFailure(
          message: 'errors.other.error'.tr(),
        );
    }
  }
}
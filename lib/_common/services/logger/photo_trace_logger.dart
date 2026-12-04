import 'logger_service.dart';

/// Opt-in photo pipeline tracer (capture / compress stages).
class PhotoTraceLogger {
  PhotoTraceLogger._();

  static const _tag = 'PHOTO_TRACE';

  static bool enabled = false;

  /// [stage] — short stage identifier (e.g. 'capture.done').
  static void log(
    String stage, {
    String? stableImageId,
    String? details,
    int? bytes,
    int? elapsedMs,
  }) {
    if (!enabled) return;

    final currentTime = DateTime.now();
    final parts = <String>[
      _tag,
      '$currentTime',
      'stage=$stage',
      if (stableImageId != null && stableImageId.isNotEmpty) 'stableImageId=$stableImageId',
      if (bytes != null) 'bytes=$bytes (${(bytes / 1024).toStringAsFixed(1)}KB)',
      if (elapsedMs != null) 'elapsedMs=$elapsedMs',
      if (details != null && details.isNotEmpty) details,
    ];

    LoggerService.logTrace(parts.join(' | '));
  }
}

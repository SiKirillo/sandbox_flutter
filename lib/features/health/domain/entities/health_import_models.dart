part of '../../health.dart';

enum HealthConnectReadyStatus {
  ready,
  unsupportedPlatform,
  sdkUnavailable,
  sdkUpdateRequired,
  permissionDenied,
}

class HealthConnectReadyResult {
  final HealthConnectReadyStatus status;
  final String message;

  const HealthConnectReadyResult({required this.status, required this.message});

  bool get isReady => status == HealthConnectReadyStatus.ready;
}

class HealthImportResult {
  final int importedCount;
  final String? errorMessage;

  const HealthImportResult.success(this.importedCount) : errorMessage = null;

  const HealthImportResult.failure(this.errorMessage) : importedCount = 0;

  bool get isSuccess => errorMessage == null;
  int get count => importedCount;

  void notify() {
    final notifications = locator<InAppNotificationProvider>();
    if (!isSuccess) {
      notifications.addNotification(
        InAppNotificationData.warning(
          message: errorMessage ?? 'health.import_error'.tr(),
        ),
      );
      return;
    }

    notifications.addNotification(
      InAppNotificationData.success(
        message: importedCount > 0
            ? 'health.import_success'.tr(namedArgs: {'count': '$importedCount'})
            : 'health.import_empty'.tr(),
      ),
    );
  }
}

enum HealthActivityImportKind { workout, daily }

class HealthActivityImportCandidate {
  final String id;
  final HealthActivityImportKind kind;
  final DateTime start;
  final DateTime end;
  final String activityTypeLabel;
  final HealthWorkoutActivityType workoutType;
  final int? steps;
  final double? distanceMeters;
  final double? caloriesKcal;
  final String sourceName;
  final HealthActivityEntity? catalogActivity;
  final bool alreadyImported;

  const HealthActivityImportCandidate({
    required this.id,
    required this.kind,
    required this.start,
    required this.end,
    required this.activityTypeLabel,
    required this.workoutType,
    this.steps,
    this.distanceMeters,
    this.caloriesKcal,
    required this.sourceName,
    this.catalogActivity,
    this.alreadyImported = false,
  });

  bool get canImport => catalogActivity != null && !alreadyImported;

  String get displaySourceName {
    final trimmed = sourceName.trim();
    if (trimmed.isEmpty) {
      return '';
    }

    final lower = trimmed.toLowerCase();
    if (lower == 'health connect' ||
        lower == 'health_connect' ||
        lower == 'com.google.android.apps.healthdata' ||
        lower == 'com.google.android.apps.healthdata.debug') {
      return 'Health Connect';
    }

    if (lower == 'com.example.sandbox_flutter' ||
        lower == 'sandbox_flutter' ||
        (locator.isRegistered<DeviceService>() &&
            lower == locator<DeviceService>().packageData.packageName.toLowerCase())) {
      return 'health.source_current_app'.tr();
    }

    return 'health.source_smart_device'.tr();
  }

  Duration get duration {
    final diff = end.difference(start);
    if (diff.inSeconds > 0) {
      return diff;
    }

    return _estimateDailyDuration(
      steps: steps,
      distanceMeters: distanceMeters,
    );
  }

  HealthActivityImportCandidate copyWith({
    HealthActivityEntity? catalogActivity,
    bool? alreadyImported,
  }) {
    return HealthActivityImportCandidate(
      id: id,
      kind: kind,
      start: start,
      end: end,
      activityTypeLabel: activityTypeLabel,
      workoutType: workoutType,
      steps: steps,
      distanceMeters: distanceMeters,
      caloriesKcal: caloriesKcal,
      sourceName: sourceName,
      catalogActivity: catalogActivity ?? this.catalogActivity,
      alreadyImported: alreadyImported ?? this.alreadyImported,
    );
  }
}

Duration _estimateDailyDuration({int? steps, double? distanceMeters}) {
  if (distanceMeters != null && distanceMeters > 0) {
    final seconds = (distanceMeters / 1.4).round();
    return Duration(seconds: seconds.clamp(60, 8 * 3600));
  }

  if (steps != null && steps > 0) {
    final seconds = (steps * 0.7).round();
    return Duration(seconds: seconds.clamp(60, 8 * 3600));
  }

  return const Duration(minutes: 30);
}

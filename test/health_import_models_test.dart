import 'package:flutter_test/flutter_test.dart';
import 'package:health/health.dart';
import 'package:sandbox_flutter/features/health/health.dart';

void main() {
  group('HealthImportResult', () {
    test('success and failure constructors', () {
      const success = HealthImportResult.success(3);
      expect(success.isSuccess, isTrue);
      expect(success.count, 3);
      expect(success.errorMessage, isNull);

      const failure = HealthImportResult.failure('boom');
      expect(failure.isSuccess, isFalse);
      expect(failure.count, 0);
      expect(failure.errorMessage, 'boom');
    });
  });

  group('HealthActivityImportCandidate.displaySourceName', () {
    HealthActivityImportCandidate candidate(String sourceName) {
      final now = DateTime(2026, 1, 1);
      return HealthActivityImportCandidate(
        id: '1',
        kind: HealthActivityImportKind.workout,
        start: now,
        end: now.add(const Duration(minutes: 30)),
        activityTypeLabel: 'Run',
        workoutType: HealthWorkoutActivityType.RUNNING,
        sourceName: sourceName,
      );
    }

    test('maps Health Connect package ids', () {
      expect(
        candidate('com.google.android.apps.healthdata').displaySourceName(),
        'Health Connect',
      );
    });

    test('maps current package via argument without locator', () {
      expect(
        candidate('com.my.app').displaySourceName(currentPackageName: 'com.my.app'),
        'health.source_current_app',
      );
    });

    test('falls back for unknown sources', () {
      expect(
        candidate('some.wearable.vendor').displaySourceName(),
        'health.source_smart_device',
      );
    });
  });
}

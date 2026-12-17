part of '../../health.dart';

enum HealthActivitySource {
  library(1),
  healthConnect(2);

  final int value;

  const HealthActivitySource(this.value);
}

final class HealthActivityEntity {
  final int id;
  final int elementId;
  final String name;
  final String detailText;
  final DateTime date;
  final int startTime;
  final Duration duration;
  final double calories;
  final HealthActivitySource source;

  const HealthActivityEntity({
    required this.id,
    required this.elementId,
    required this.name,
    required this.detailText,
    required this.date,
    required this.startTime,
    required this.duration,
    required this.calories,
    this.source = HealthActivitySource.library,
  });

  HealthActivityEntity copyWith({
    int? id,
    int? elementId,
    String? name,
    String? detailText,
    DateTime? date,
    int? startTime,
    Duration? duration,
    double? calories,
    HealthActivitySource? source,
  }) {
    return HealthActivityEntity(
      id: id ?? this.id,
      elementId: elementId ?? this.elementId,
      name: name ?? this.name,
      detailText: detailText ?? this.detailText,
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      duration: duration ?? this.duration,
      calories: calories ?? this.calories,
      source: source ?? this.source,
    );
  }
}

final class HealthDayEntity {
  final DateTime date;
  final List<HealthActivityEntity> activities;

  const HealthDayEntity({
    required this.date,
    required this.activities,
  });
}

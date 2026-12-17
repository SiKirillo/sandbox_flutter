part of '../../health.dart';

/// In-memory catalog + diary days for Health Connect sandbox flows.
final class HealthActivityRepository {
  final List<HealthActivityEntity> _catalog = [
    _catalogItem(1, 'Бег', 'Кардио на открытом воздухе или дорожке', 300),
    _catalogItem(2, 'Ходьба', 'Пешая активность и шаги за день', 180),
    _catalogItem(3, 'Велосипед', 'Велопрогулка или велотренажёр', 250),
    _catalogItem(4, 'Плавание', 'Бассейн или открытая вода', 280),
    _catalogItem(5, 'Йога', 'Растяжка и дыхательные практики', 120),
    _catalogItem(6, 'Пилатес', 'Укрепление корпуса', 150),
    _catalogItem(7, 'Силовая тренировка', 'Тренажёрный зал и свободные веса', 220),
    _catalogItem(8, 'Танцы', 'Танцевальная активность', 200),
    _catalogItem(9, 'Эллипс', 'Эллиптический тренажёр', 240),
    _catalogItem(10, 'Гребля', 'Гребной тренажёр', 260),
    _catalogItem(11, 'Бокс', 'Удары и кардио-раунды', 320),
    _catalogItem(12, 'Интервальная тренировка', 'HIIT и интервалы', 350),
    _catalogItem(13, 'Лестница', 'Подъём по лестнице', 280),
    _catalogItem(14, 'Поход', 'Хайкинг и пересечёнка', 270),
    _catalogItem(15, 'Теннис', 'Большой или настольный теннис', 230),
  ];

  final Map<String, List<HealthActivityEntity>> _days = {};
  int _nextId = 1000;

  static HealthActivityEntity _catalogItem(int id, String name, String detail, double calories) {
    return HealthActivityEntity(
      id: id,
      elementId: id,
      name: name,
      detailText: detail,
      date: DateTime(1970),
      startTime: 0,
      duration: const Duration(minutes: 30),
      calories: calories,
    );
  }

  Future<List<HealthActivityEntity>> getAllActivities(String? query) async {
    final trimmed = query?.trim().toLowerCase() ?? '';
    if (trimmed.isEmpty) {
      return List<HealthActivityEntity>.from(_catalog);
    }

    return _catalog.where((activity) => activity.name.toLowerCase().contains(trimmed)).toList();
  }

  Future<HealthDayEntity?> getActivityDay(DateTime date) async {
    final key = _dayKey(date);
    final activities = _days[key];
    if (activities == null) {
      return HealthDayEntity(date: DateTime(date.year, date.month, date.day), activities: const []);
    }

    return HealthDayEntity(
      date: DateTime(date.year, date.month, date.day),
      activities: List.unmodifiable(activities),
    );
  }

  Future<void> addActivity(HealthActivityEntity entity) async {
    final key = _dayKey(entity.date);
    final stored = entity.copyWith(id: _nextId++);
    final list = _days.putIfAbsent(key, () => <HealthActivityEntity>[]);
    list.add(stored);
  }

  String _dayKey(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }
}

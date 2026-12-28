part of '../health.dart';

class HealthConnectService extends ChangeNotifier {
  HealthConnectService() : _health = Health() {
    _prefsLoad = _reloadPreferences();
  }

  static const _defaultLookback = Duration(days: 30);
  static const _candidateCacheTtl = Duration(seconds: 45);
  static const _openChannel = MethodChannel('health_connect_link');
  static const _autoImportKey = 'auto_import';
  static const _importedIdsKey = 'imported_ids';
  static const _permissionsPromptedKey = 'permissions_prompted';
  static const _syncPromptShownKey = 'sync_prompt_shown';

  static const List<HealthDataType> _types = [
    HealthDataType.WORKOUT,
    HealthDataType.STEPS,
    HealthDataType.DISTANCE_DELTA,
    HealthDataType.ACTIVE_ENERGY_BURNED,
    HealthDataType.TOTAL_CALORIES_BURNED,
  ];

  static const List<HealthDataType> _coreTypes = [
    HealthDataType.WORKOUT,
    HealthDataType.STEPS,
    HealthDataType.DISTANCE_DELTA,
    HealthDataType.ACTIVE_ENERGY_BURNED,
  ];

  final Health _health;
  final _preferences = const CustomPreferencesDatasource(
    id: '${CustomPreferencesDatasource.safeKey}health_connect',
  );

  bool _configured = false;
  bool _autoImportEnabled = false;
  bool _permissionsPrompted = false;
  bool _syncPromptShown = false;
  List<String> _importedIds = [];
  List<HealthActivityEntity> _catalogCache = const [];
  List<HealthActivityImportCandidate> _candidateCache = const [];
  DateTime? _candidateCacheAt;
  Future<void>? _candidateLoad;
  bool _isAutoImporting = false;
  String _sessionKey = 'guest';
  Future<void>? _prefsLoad;
  Future<HealthConnectReadyResult>? _ensureReadyInFlight;

  bool get isAutoImportEnabled => _autoImportEnabled;
  bool get hasPromptedPermissions => _permissionsPrompted;

  String _scoped(String key) => '$_sessionKey.$key';

  Future<void> _ensurePrefsLoaded() async {
    await (_prefsLoad ??= _reloadPreferences());
  }

  Future<void> _reloadPreferences() async {
    _sessionKey = locator<HealthSessionScope>()();
    final wasEnabled = _autoImportEnabled;
    _autoImportEnabled =
        _preferences.read(_scoped(_autoImportKey)) as bool? ?? false;
    _permissionsPrompted =
        _preferences.read(_scoped(_permissionsPromptedKey)) as bool? ?? false;
    _syncPromptShown =
        _preferences.read(_scoped(_syncPromptShownKey)) as bool? ?? false;
    final stored = _preferences.read(_scoped(_importedIdsKey));
    if (stored is List) {
      _importedIds = stored.map((item) => item.toString()).toList();
    } else {
      _importedIds = [];
    }
    if (wasEnabled != _autoImportEnabled) {
      notifyListeners();
    }
  }

  Future<void> setAutoImportEnabled(bool value) async {
    await _ensurePrefsLoaded();
    if (_autoImportEnabled == value) {
      return;
    }

    _autoImportEnabled = value;
    notifyListeners();
    await _preferences.write(_scoped(_autoImportKey), value);
  }

  Future<void> markImported(Iterable<String> ids) async {
    await _ensurePrefsLoaded();
    final newIds = ids.where((id) => !_importedIds.contains(id)).toList();
    if (newIds.isEmpty) {
      return;
    }

    _importedIds = [..._importedIds, ...newIds];
    await _preferences.write(_scoped(_importedIdsKey), _importedIds);
    final imported = newIds.toSet();
    _candidateCache = [
      for (final candidate in _candidateCache)
        if (imported.contains(candidate.id))
          candidate.copyWith(alreadyImported: true)
        else
          candidate,
    ];

    notifyListeners();
  }

  void resetForUserSession() {
    LoggerService.logTrace('HealthConnectService -> resetForUserSession()');
    _catalogCache = const [];
    _candidateCache = const [];
    _candidateCacheAt = null;
    _candidateLoad = null;
    _isAutoImporting = false;
    _prefsLoad = _reloadPreferences();
    notifyListeners();
  }

  bool get _isCandidateCacheFresh =>
      _candidateCacheAt != null &&
      DateTime.now().difference(_candidateCacheAt!) < _candidateCacheTtl;

  List<HealthActivityImportCandidate> unresolvedForDay(DateTime day) {
    final key = _calendarDayKey(day);
    return [
      for (final candidate in _candidateCache)
        if (!candidate.alreadyImported &&
            candidate.catalogActivity == null &&
            _calendarDayKey(candidate.start) == key)
          candidate,
    ];
  }

  Future<void> refreshCandidateCache({bool force = false}) async {
    LoggerService.logTrace('HealthConnectService -> refreshCandidateCache()');
    if (!Platform.isAndroid) {
      _replaceCandidateCache(const []);
      return;
    }

    if (!force && _isCandidateCacheFresh) {
      return;
    }

    final inFlight = _candidateLoad;
    if (inFlight != null) {
      await inFlight;
      if (!force || _isCandidateCacheFresh) {
        return;
      }
    }

    final load = _loadCandidateCache();
    _candidateLoad = load;

    try {
      await load;
    } finally {
      if (identical(_candidateLoad, load)) {
        _candidateLoad = null;
      }
    }
  }

  Future<void> _loadCandidateCache() async {
    try {
      if (!await hasRequiredPermissions()) {
        _replaceCandidateCache(const []);
        return;
      }

      final marked = await withAlreadyImportedStatus(
        await readImportCandidates(),
      );
      _replaceCandidateCache(marked);
    } on Exception catch (e, stackTrace) {
      LoggerService.logError(
        'HealthConnectService -> _loadCandidateCache() failed',
        exception: e,
        stackTrace: stackTrace,
      );
    }
  }

  void _replaceCandidateCache(List<HealthActivityImportCandidate> candidates) {
    _candidateCache = List.unmodifiable(candidates);
    _candidateCacheAt = DateTime.now();
    notifyListeners();
  }

  Future<void> openHealthConnect() async {
    LoggerService.logTrace('HealthConnectService -> openHealthConnect()');
    if (!Platform.isAndroid) {
      return;
    }

    final sdkInt = (await DeviceInfoPlugin().androidInfo).version.sdkInt;
    if (sdkInt < 28) {
      return;
    }

    try {
      await _openChannel.invokeMethod<bool>('open');
    } on PlatformException catch (e, stackTrace) {
      LoggerService.logError(
        'HealthConnectService -> openHealthConnect() failed',
        exception: e,
        stackTrace: stackTrace,
      );
    }
  }

  Future<bool> isSyncPromptShown() async {
    await _ensurePrefsLoaded();
    return _syncPromptShown;
  }

  Future<void> markSyncPromptShown() async {
    await _ensurePrefsLoaded();
    if (_syncPromptShown) {
      return;
    }

    _syncPromptShown = true;
    await _preferences.write(_scoped(_syncPromptShownKey), true);
  }

  Future<void> _markPermissionsPrompted() async {
    await _ensurePrefsLoaded();
    if (_permissionsPrompted) {
      return;
    }

    _permissionsPrompted = true;
    await _preferences.write(_scoped(_permissionsPromptedKey), true);
  }

  Future<HealthConnectReadyResult> _prepareSdk({
    required bool installIfMissing,
  }) async {
    if (!Platform.isAndroid) {
      return HealthConnectReadyResult(
        status: HealthConnectReadyStatus.unsupportedPlatform,
        message: 'health.android_only'.tr(),
      );
    }

    final sdkInt = (await DeviceInfoPlugin().androidInfo).version.sdkInt;
    if (sdkInt < 28) {
      return HealthConnectReadyResult(
        status: HealthConnectReadyStatus.unsupportedPlatform,
        message: 'health.android_version'.tr(),
      );
    }

    if (!_configured) {
      await _health.configure();
      _configured = true;
    }

    final sdkStatus = await _health.getHealthConnectSdkStatus();
    if (sdkStatus == HealthConnectSdkStatus.sdkAvailable) {
      return const HealthConnectReadyResult(
        status: HealthConnectReadyStatus.ready,
        message: '',
      );
    }

    if (installIfMissing) {
      await _health.installHealthConnect();
    }

    if (sdkStatus ==
        HealthConnectSdkStatus.sdkUnavailableProviderUpdateRequired) {
      return HealthConnectReadyResult(
        status: HealthConnectReadyStatus.sdkUpdateRequired,
        message: 'health.sdk_update_required'.tr(),
      );
    }

    return HealthConnectReadyResult(
      status: HealthConnectReadyStatus.sdkUnavailable,
      message: 'health.sdk_unavailable'.tr(),
    );
  }

  Future<bool> hasRequiredPermissions() async {
    LoggerService.logTrace('HealthConnectService -> hasRequiredPermissions()');
    try {
      final sdk = await _prepareSdk(installIfMissing: false);
      if (!sdk.isReady) {
        return false;
      }

      return await _hasHealthPermissionsGranted();
    } on Exception catch (e, stackTrace) {
      LoggerService.logError(
        'HealthConnectService -> hasRequiredPermissions() failed',
        exception: e,
        stackTrace: stackTrace,
      );
      return false;
    }
  }

  Future<HealthConnectReadyResult> ensureReady() {
    LoggerService.logTrace('HealthConnectService -> ensureReady()');
    return _ensureReadyInFlight ??= _ensureReady().whenComplete(() {
      _ensureReadyInFlight = null;
    });
  }

  Future<HealthConnectReadyResult> _ensureReady() async {
    try {
      final sdk = await _prepareSdk(installIfMissing: true);
      if (!sdk.isReady) {
        await _markPermissionsPrompted();
        return sdk;
      }

      if (await _hasHealthPermissionsGranted()) {
        await _markPermissionsPrompted();
        return const HealthConnectReadyResult(
          status: HealthConnectReadyStatus.ready,
          message: '',
        );
      }

      final authorized = await _ensureHealthPermissions();
      if (authorized) {
        await Permission.activityRecognition.request();
        final historyAuthorized = await _health.isHealthDataHistoryAuthorized();
        if (!historyAuthorized) {
          await _health.requestHealthDataHistoryAuthorization();
        }

        await _markPermissionsPrompted();
        return const HealthConnectReadyResult(
          status: HealthConnectReadyStatus.ready,
          message: '',
        );
      }

      return HealthConnectReadyResult(
        status: HealthConnectReadyStatus.permissionDenied,
        message: 'health.permission_denied'.tr(),
      );
    } on Exception catch (e, stackTrace) {
      LoggerService.logError(
        'HealthConnectService -> ensureReady() failed',
        exception: e,
        stackTrace: stackTrace,
      );

      await _markPermissionsPrompted();
      return HealthConnectReadyResult(
        status: HealthConnectReadyStatus.permissionDenied,
        message: 'health.connect_failed'.tr(),
      );
    }
  }

  Future<HealthImportResult> importNewCandidates({
    DateTime? from,
    DateTime? to,
  }) async {
    LoggerService.logTrace('HealthConnectService -> importNewCandidates()');
    if (!Platform.isAndroid) {
      return HealthImportResult.failure('health.android_only'.tr());
    }

    if (_isAutoImporting) {
      return HealthImportResult.failure('health.import_in_progress'.tr());
    }

    _isAutoImporting = true;
    try {
      if (!await hasRequiredPermissions()) {
        return HealthImportResult.failure('health.permission_denied'.tr());
      }

      final marked = await withAlreadyImportedStatus(
        await readImportCandidates(from: from, to: to),
      );

      _replaceCandidateCache(marked);
      return await _importEligibleCandidates(marked);
    } on Exception catch (e, stackTrace) {
      LoggerService.logError(
        'HealthConnectService -> importNewCandidates() failed',
        exception: e,
        stackTrace: stackTrace,
      );

      return HealthImportResult.failure('health.import_error_details'.tr());
    } finally {
      _isAutoImporting = false;
    }
  }

  Future<HealthImportResult> importEligibleCandidates(
    Iterable<HealthActivityImportCandidate> candidates,
  ) {
    return _importEligibleCandidates(candidates);
  }

  Future<HealthImportResult> _importEligibleCandidates(
    Iterable<HealthActivityImportCandidate> candidates,
  ) async {
    await _ensurePrefsLoaded();
    final importable = [
      for (final candidate in candidates)
        if (candidate.canImport && !_importedIds.contains(candidate.id))
          candidate,
    ];

    if (importable.isEmpty) {
      return const HealthImportResult.success(0);
    }

    final diaryDays = await _loadDiaryDays(
      importable.map((item) => item.start),
    );
    final existingSlots = <String>{};
    final unverifiedDays = <String>{};

    for (final entry in diaryDays.entries) {
      if (entry.value == null) {
        unverifiedDays.add(entry.key);
        continue;
      }

      for (final activity in entry.value!.activities) {
        existingSlots.add(
          _diarySlotKey(
            activity.date,
            activity.startTime,
            activity.duration.inSeconds,
          ),
        );
      }
    }

    final rememberedIds = <String>[];
    final addedIds = <String>[];

    for (final candidate in importable) {
      final entity = toDiaryActivity(candidate);
      if (entity == null) {
        continue;
      }

      final dayKey = _calendarDayKey(entity.date);
      if (unverifiedDays.contains(dayKey)) {
        LoggerService.logWarning(
          'HealthConnectService -> skip import, diary day $dayKey is unverified',
        );
        continue;
      }

      final slotKey = _diarySlotKey(
        entity.date,
        entity.startTime,
        entity.duration.inSeconds,
      );

      if (existingSlots.contains(slotKey)) {
        LoggerService.logInfo(
          'HealthConnectService -> skip already imported slot $slotKey',
        );
        rememberedIds.add(candidate.id);
        continue;
      }

      await locator<HealthActivityRepository>().addActivity(entity);
      existingSlots.add(slotKey);
      addedIds.add(candidate.id);
      rememberedIds.add(candidate.id);
    }

    await markImported(rememberedIds);
    return HealthImportResult.success(addedIds.length);
  }

  Future<Map<String, HealthDayEntity?>> _loadDiaryDays(
    Iterable<DateTime> dates,
  ) async {
    final result = <String, HealthDayEntity?>{};
    final uniqueDays = {
      for (final date in dates) _calendarDayKey(date): _dateOnly(date),
    };

    for (final entry in uniqueDays.entries) {
      try {
        result[entry.key] = await locator<HealthActivityRepository>()
            .getActivityDay(entry.value);
      } on Exception catch (e, stackTrace) {
        LoggerService.logError(
          'HealthConnectService -> _loadDiaryDays(${entry.key}) failed',
          exception: e,
          stackTrace: stackTrace,
        );
        result[entry.key] = null;
      }
    }

    return result;
  }

  DateTime _dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  String _calendarDayKey(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  String _diarySlotKey(DateTime date, int startTime, int durationSeconds) {
    return '${_calendarDayKey(date)}|$startTime|$durationSeconds';
  }

  String _candidateSlotKey(HealthActivityImportCandidate candidate) {
    final startTime =
        candidate.start.hour * 3600 +
        candidate.start.minute * 60 +
        candidate.start.second;
    return _diarySlotKey(
      candidate.start,
      startTime,
      candidate.duration.inSeconds,
    );
  }

  Future<List<HealthActivityImportCandidate>> withAlreadyImportedStatus(
    List<HealthActivityImportCandidate> candidates,
  ) async {
    if (candidates.isEmpty) {
      return candidates;
    }
    await _ensurePrefsLoaded();

    final diaryDays = await _loadDiaryDays(
      candidates.map((item) => item.start),
    );
    final existingSlots = <String>{};
    for (final day in diaryDays.values) {
      if (day == null) {
        continue;
      }

      for (final activity in day.activities) {
        existingSlots.add(
          _diarySlotKey(
            activity.date,
            activity.startTime,
            activity.duration.inSeconds,
          ),
        );
      }
    }

    return [
      for (final candidate in candidates)
        candidate.copyWith(
          alreadyImported:
              _importedIds.contains(candidate.id) ||
              existingSlots.contains(_candidateSlotKey(candidate)),
        ),
    ];
  }

  Future<bool> _hasAccess(
    List<HealthDataType> types,
    HealthDataAccess access,
  ) async {
    final permissions = List<HealthDataAccess>.filled(types.length, access);
    return await _health.hasPermissions(types, permissions: permissions) ==
        true;
  }

  Future<bool> _hasHealthPermissionsGranted() async {
    if (await _hasAccess(_coreTypes, HealthDataAccess.READ_WRITE)) {
      return true;
    }

    if (await _hasAccess(_coreTypes, HealthDataAccess.READ)) {
      return true;
    }

    if (await _hasAccess(const [
      HealthDataType.WORKOUT,
    ], HealthDataAccess.READ_WRITE)) {
      return true;
    }

    if (await _hasAccess(const [
      HealthDataType.WORKOUT,
    ], HealthDataAccess.READ)) {
      return true;
    }

    return false;
  }

  Future<bool> _ensureHealthPermissions() async {
    if (await _hasHealthPermissionsGranted()) {
      return true;
    }

    final access = List<HealthDataAccess>.filled(
      _types.length,
      HealthDataAccess.READ_WRITE,
    );

    await _health.requestAuthorization(_types, permissions: access);

    for (int attempt = 0; attempt < 6; attempt++) {
      await Future<void>.delayed(
        Duration(milliseconds: attempt == 0 ? 250 : 400),
      );

      if (await _hasHealthPermissionsGranted()) {
        return true;
      }
    }
    return false;
  }

  Future<List<HealthActivityImportCandidate>> readImportCandidates({
    DateTime? from,
    DateTime? to,
  }) async {
    LoggerService.logTrace('HealthConnectService -> readImportCandidates()');
    final end = to ?? DateTime.now();
    final start = from ?? end.subtract(_defaultLookback);

    await _ensureCatalogCache();

    final candidates = <HealthActivityImportCandidate>[];
    candidates.addAll(await _readWorkouts(start, end));
    candidates.addAll(await _readDailySummaries(start, end));
    candidates.sort((a, b) => b.start.compareTo(a.start));
    return candidates;
  }

  Future<List<HealthActivityEntity>> searchCatalog(String query) async {
    LoggerService.logTrace('HealthConnectService -> searchCatalog()');
    await _ensureCatalogCache();
    final trimmed = query.trim().toLowerCase();
    if (trimmed.isEmpty) {
      return List<HealthActivityEntity>.from(_catalogCache);
    }

    final local = _catalogCache
        .where((activity) => activity.name.toLowerCase().contains(trimmed))
        .toList();
    if (local.isNotEmpty) {
      return local;
    }

    try {
      return await locator<HealthActivityRepository>().getAllActivities(query);
    } on Exception catch (e, stackTrace) {
      LoggerService.logError(
        'HealthConnectService -> searchCatalog() failed',
        exception: e,
        stackTrace: stackTrace,
      );
      return const [];
    }
  }

  HealthActivityEntity? toDiaryActivity(
    HealthActivityImportCandidate candidate,
  ) {
    final catalog = candidate.catalogActivity;
    if (catalog == null) {
      return null;
    }

    return catalog.copyWith(
      date: candidate.start,
      startTime:
          candidate.start.hour * 3600 +
          candidate.start.minute * 60 +
          candidate.start.second,
      duration: candidate.duration,
      calories: candidate.caloriesKcal ?? catalog.calories,
      source: HealthActivitySource.healthConnect,
    );
  }

  Future<bool> writeWorkout(HealthActivityEntity activity) async {
    LoggerService.logTrace('HealthConnectService -> writeWorkout()');
    final ready = await ensureReady();
    if (!ready.isReady) {
      LoggerService.logWarning(
        'HealthConnectService -> writeWorkout() skipped: ${ready.message}',
      );
      return false;
    }

    try {
      final start = _resolveActivityStart(activity);
      var end = start.add(activity.duration);
      if (!end.isAfter(start)) {
        end = start.add(const Duration(minutes: 1));
      }

      final calories = activity.calories.round();
      return await _health.writeWorkoutData(
        activityType: mapCatalogNameToWorkoutType(activity.name),
        start: start,
        end: end,
        totalEnergyBurned: calories > 0 ? calories : null,
        title: activity.name,
        recordingMethod: RecordingMethod.manual,
      );
    } on Exception catch (e, stackTrace) {
      LoggerService.logError(
        'HealthConnectService -> writeWorkout() failed',
        exception: e,
        stackTrace: stackTrace,
      );

      return false;
    }
  }

  HealthWorkoutActivityType mapCatalogNameToWorkoutType(String name) {
    final n = name.toLowerCase();
    if (n.contains('бег') || n.contains('run')) {
      return HealthWorkoutActivityType.RUNNING;
    }

    if (n.contains('ходьб') || n.contains('walk') || n.contains('шаг')) {
      return HealthWorkoutActivityType.WALKING;
    }

    if (n.contains('велосипед') ||
        n.contains('вело') ||
        n.contains('bike') ||
        n.contains('цикл')) {
      return HealthWorkoutActivityType.BIKING;
    }

    if (n.contains('плав') || n.contains('swim')) {
      return HealthWorkoutActivityType.SWIMMING_POOL;
    }

    if (n.contains('йог')) {
      return HealthWorkoutActivityType.YOGA;
    }

    if (n.contains('пилатес')) {
      return HealthWorkoutActivityType.PILATES;
    }

    if (n.contains('силов') ||
        n.contains('тренаж') ||
        n.contains('жим') ||
        n.contains('тяг') ||
        n.contains('присед')) {
      return HealthWorkoutActivityType.STRENGTH_TRAINING;
    }

    if (n.contains('танц') || n.contains('dance')) {
      return HealthWorkoutActivityType.DANCING;
    }

    if (n.contains('эллипс')) {
      return HealthWorkoutActivityType.ELLIPTICAL;
    }

    if (n.contains('гребл') || n.contains('row')) {
      return HealthWorkoutActivityType.ROWING;
    }

    if (n.contains('бокс') || n.contains('box')) {
      return HealthWorkoutActivityType.BOXING;
    }

    if (n.contains('hiit') || n.contains('интервал')) {
      return HealthWorkoutActivityType.HIGH_INTENSITY_INTERVAL_TRAINING;
    }

    if (n.contains('лестниц') || n.contains('stair')) {
      return HealthWorkoutActivityType.STAIR_CLIMBING;
    }

    if (n.contains('поход') || n.contains('hike')) {
      return HealthWorkoutActivityType.HIKING;
    }

    if (n.contains('теннис')) {
      return HealthWorkoutActivityType.TENNIS;
    }

    return HealthWorkoutActivityType.OTHER;
  }

  Future<void> _ensureCatalogCache() async {
    if (_catalogCache.isNotEmpty) {
      return;
    }

    try {
      _catalogCache = await locator<HealthActivityRepository>()
          .getAllActivities(null);
    } on Exception catch (e, stackTrace) {
      LoggerService.logError(
        'HealthConnectService -> _ensureCatalogCache() failed',
        exception: e,
        stackTrace: stackTrace,
      );
      _catalogCache = const [];
    }
  }

  HealthActivityEntity? _mapWorkoutToCatalog(
    HealthWorkoutActivityType type, {
    bool isDaily = false,
  }) {
    final keyword = isDaily ? 'ходьб' : _searchKeywordFor(type);
    if (keyword.isEmpty) {
      return null;
    }

    return _pickCatalogByKeyword(keyword);
  }

  HealthActivityEntity? _pickCatalogByKeyword(String keyword) {
    final matches = _catalogCache
        .where((activity) => activity.name.toLowerCase().contains(keyword))
        .toList();
    if (matches.isEmpty) {
      return null;
    }

    matches.sort((a, b) {
      final aName = a.name.toLowerCase();
      final bName = b.name.toLowerCase();
      final aStarts = aName.startsWith(keyword) ? 0 : 1;
      final bStarts = bName.startsWith(keyword) ? 0 : 1;
      if (aStarts != bStarts) {
        return aStarts - bStarts;
      }

      return aName.length.compareTo(bName.length);
    });

    return matches.first;
  }

  String _searchKeywordFor(HealthWorkoutActivityType type) {
    return switch (type) {
      HealthWorkoutActivityType.RUNNING ||
      HealthWorkoutActivityType.RUNNING_TREADMILL => 'бег',
      HealthWorkoutActivityType.WALKING ||
      HealthWorkoutActivityType.WALKING_TREADMILL => 'ходьб',
      HealthWorkoutActivityType.BIKING ||
      HealthWorkoutActivityType.BIKING_STATIONARY => 'велосипед',
      HealthWorkoutActivityType.SWIMMING ||
      HealthWorkoutActivityType.SWIMMING_POOL ||
      HealthWorkoutActivityType.SWIMMING_OPEN_WATER => 'плав',
      HealthWorkoutActivityType.YOGA => 'йог',
      HealthWorkoutActivityType.PILATES => 'пилатес',
      HealthWorkoutActivityType.STRENGTH_TRAINING ||
      HealthWorkoutActivityType.WEIGHTLIFTING ||
      HealthWorkoutActivityType.FUNCTIONAL_STRENGTH_TRAINING ||
      HealthWorkoutActivityType.TRADITIONAL_STRENGTH_TRAINING ||
      HealthWorkoutActivityType.CALISTHENICS => 'силов',
      HealthWorkoutActivityType.DANCING ||
      HealthWorkoutActivityType.CARDIO_DANCE ||
      HealthWorkoutActivityType.SOCIAL_DANCE => 'танц',
      HealthWorkoutActivityType.ELLIPTICAL => 'эллипс',
      HealthWorkoutActivityType.ROWING ||
      HealthWorkoutActivityType.ROWING_MACHINE => 'гребл',
      HealthWorkoutActivityType.BOXING ||
      HealthWorkoutActivityType.KICKBOXING => 'бокс',
      HealthWorkoutActivityType.HIGH_INTENSITY_INTERVAL_TRAINING => 'интервал',
      HealthWorkoutActivityType.STAIR_CLIMBING ||
      HealthWorkoutActivityType.STAIR_CLIMBING_MACHINE ||
      HealthWorkoutActivityType.STAIRS => 'лестниц',
      HealthWorkoutActivityType.HIKING => 'поход',
      HealthWorkoutActivityType.TENNIS ||
      HealthWorkoutActivityType.TABLE_TENNIS => 'теннис',
      _ => '',
    };
  }

  DateTime _resolveActivityStart(HealthActivityEntity activity) {
    final day = DateTime(
      activity.date.year,
      activity.date.month,
      activity.date.day,
    );

    if (activity.startTime > 0) {
      return day.add(Duration(seconds: activity.startTime));
    }

    return DateTime(
      activity.date.year,
      activity.date.month,
      activity.date.day,
      activity.date.hour,
      activity.date.minute,
      activity.date.second,
    );
  }

  Future<List<HealthActivityImportCandidate>> _readWorkouts(
    DateTime start,
    DateTime end,
  ) async {
    final points = await _health.getHealthDataFromTypes(
      types: const [HealthDataType.WORKOUT],
      startTime: start,
      endTime: end,
    );

    final result = <HealthActivityImportCandidate>[];
    for (final point in points) {
      final value = point.value;
      if (value is! WorkoutHealthValue) {
        continue;
      }

      final steps =
          value.totalSteps ?? point.workoutSummary?.totalSteps.toInt();
      final distance =
          value.totalDistance?.toDouble() ??
          point.workoutSummary?.totalDistance.toDouble();
      final calories =
          value.totalEnergyBurned?.toDouble() ??
          point.workoutSummary?.totalEnergyBurned.toDouble();
      result.add(
        HealthActivityImportCandidate(
          id: point.uuid.isNotEmpty
              ? point.uuid
              : 'workout-${point.dateFrom.millisecondsSinceEpoch}',
          kind: HealthActivityImportKind.workout,
          start: point.dateFrom,
          end: point.dateTo,
          activityTypeLabel: value.workoutActivityType.name,
          workoutType: value.workoutActivityType,
          steps: (steps == null || steps == 0) ? null : steps,
          distanceMeters: (distance == null || distance == 0) ? null : distance,
          caloriesKcal: (calories == null || calories == 0) ? null : calories,
          sourceName: point.sourceName,
          catalogActivity: _mapWorkoutToCatalog(value.workoutActivityType),
        ),
      );
    }

    return result;
  }

  Future<List<HealthActivityImportCandidate>> _readDailySummaries(
    DateTime start,
    DateTime end,
  ) async {
    final metricPoints = await _health.getHealthDataFromTypes(
      types: const [
        HealthDataType.DISTANCE_DELTA,
        HealthDataType.ACTIVE_ENERGY_BURNED,
      ],
      startTime: start,
      endTime: end,
    );

    final distanceByDay = <DateTime, double>{};
    final caloriesByDay = <DateTime, double>{};
    for (final point in metricPoints) {
      final value = point.value;
      if (value is! NumericHealthValue) {
        continue;
      }

      final day = DateTime(
        point.dateFrom.year,
        point.dateFrom.month,
        point.dateFrom.day,
      );

      final amount = value.numericValue.toDouble();
      if (point.type == HealthDataType.DISTANCE_DELTA) {
        distanceByDay[day] = (distanceByDay[day] ?? 0) + amount;
      } else if (point.type == HealthDataType.ACTIVE_ENERGY_BURNED) {
        caloriesByDay[day] = (caloriesByDay[day] ?? 0) + amount;
      }
    }

    final result = <HealthActivityImportCandidate>[];
    var day = DateTime(start.year, start.month, start.day);
    final lastDay = DateTime(end.year, end.month, end.day);
    while (!day.isAfter(lastDay)) {
      final dayStart = day;
      final nextDay = day.add(const Duration(days: 1));
      final dayEnd = nextDay.isAfter(end) ? end : nextDay;
      int? steps;

      try {
        steps = await _health.getTotalStepsInInterval(dayStart, dayEnd);
      } on Exception catch (e, stackTrace) {
        LoggerService.logError(
          'HealthConnectService -> getTotalStepsInInterval() failed',
          exception: e,
          stackTrace: stackTrace,
        );
      }

      final distance = distanceByDay[day];
      final calories = caloriesByDay[day];
      if ((steps ?? 0) <= 0 &&
          (distance == null || distance <= 0) &&
          (calories == null || calories <= 0)) {
        day = nextDay;
        continue;
      }

      final duration = _estimateDailyDuration(
        steps: steps,
        distanceMeters: distance,
      );

      final startAt = DateTime(day.year, day.month, day.day, 8);
      result.add(
        HealthActivityImportCandidate(
          id: 'daily-${day.toIso8601String()}',
          kind: HealthActivityImportKind.daily,
          start: startAt,
          end: startAt.add(duration),
          activityTypeLabel: 'health.daily_activity'.tr(),
          workoutType: HealthWorkoutActivityType.WALKING,
          steps: (steps == null || steps == 0) ? null : steps,
          distanceMeters: (distance == null || distance == 0) ? null : distance,
          caloriesKcal: (calories == null || calories == 0) ? null : calories,
          sourceName: 'Health Connect',
          catalogActivity: _mapWorkoutToCatalog(
            HealthWorkoutActivityType.WALKING,
            isDaily: true,
          ),
        ),
      );

      day = nextDay;
    }

    return result;
  }
}

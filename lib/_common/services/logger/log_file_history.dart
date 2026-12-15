part of 'logger_service.dart';

const _logFileName = 'talker_history.log';

class _PersistentTalkerHistory implements TalkerHistory {
  final TalkerSettings settings;
  final _LogFileStore store;
  final _history = <TalkerData>[];

  _PersistentTalkerHistory({
    required this.settings,
    required List<TalkerData> initial,
    required this.store,
  }) {
    _history.addAll(initial);
  }

  @override
  List<TalkerData> get history => _history;

  @override
  void clean() {
    if (!settings.useHistory) {
      return;
    }

    _history.clear();
    store.clear();
  }

  @override
  void write(TalkerData data) {
    if (!settings.useHistory || !settings.enabled) {
      return;
    }

    if (settings.maxHistoryItems <= _history.length) {
      _history.removeAt(0);
    }

    _history.add(data);
    store.append(data);
  }
}

class _LogFileStore {
  final File _file;
  final int maxItems;
  List<String> _lines;
  Future<void> _queue = Future<void>.value();

  _LogFileStore(this._file, this._lines, this.maxItems);

  static Future<_LogFileStore> open({required int maxItems}) async {
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}${Platform.pathSeparator}$_logFileName');
    if (!await file.exists()) {
      await file.create(recursive: true);
      return _LogFileStore(file, <String>[], maxItems);
    }

    final content = await file.readAsString();
    final lines = content.split('\n').where((line) => line.trim().isNotEmpty).toList();
    final store = _LogFileStore(file, lines, maxItems);
    if (lines.length > maxItems) {
      await store._rewrite(lines.sublist(lines.length - maxItems));
    }

    return store;
  }

  List<TalkerData> readLogs() {
    final logs = <TalkerData>[];
    for (final line in _lines) {
      final log = _decodeLog(line);
      if (log != null) {
        logs.add(log);
      }
    }

    return logs;
  }

  void append(TalkerData data) {
    final String line;
    try {
      line = _encodeLog(data);
    } catch (_) {
      return;
    }

    _queue = _queue.then((_) async {
      try {
        _lines.add(line);
        if (_lines.length > maxItems) {
          await _rewrite(_lines.sublist(_lines.length - maxItems));
          return;
        }

        await _file.writeAsString('$line\n', mode: FileMode.append, flush: true);
      } catch (_) {}
    });
  }

  void clear() {
    _queue = _queue.then((_) async {
      try {
        await _rewrite(<String>[]);
      } catch (_) {}
    });
  }

  Future<void> _rewrite(List<String> lines) async {
    _lines = lines;
    final text = lines.isEmpty ? '' : '${lines.join('\n')}\n';
    await _file.writeAsString(text, flush: true);
  }
}

String _encodeLog(TalkerData data) {
  return jsonEncode({
    'time': data.time.toIso8601String(),
    'key': data.key,
    'title': data.title,
    'message': data.message,
    'text': data.generateTextMessage(),
    'exception': data.exception?.toString(),
    'stack': data.stackTrace?.toString(),
  });
}

TalkerData? _decodeLog(String line) {
  try {
    final json = jsonDecode(line);
    if (json is! Map) {
      return null;
    }

    final time = DateTime.tryParse(json['time']?.toString() ?? '') ?? DateTime.now();
    final stack = json['stack']?.toString();
    return _RestoredTalkerLog(
      message: json['message']?.toString() ?? '',
      fullText: json['text']?.toString() ?? json['message']?.toString() ?? '',
      key: json['key']?.toString(),
      title: json['title']?.toString() ?? 'log',
      time: time,
      exceptionText: json['exception']?.toString(),
      stackTrace: stack == null || stack.isEmpty ? null : StackTrace.fromString(stack),
    );
  } catch (_) {
    return null;
  }
}

class _RestoredTalkerLog extends TalkerLog {
  final String fullText;

  _RestoredTalkerLog({
    required String message,
    required this.fullText,
    required String? key,
    required String title,
    required DateTime time,
    required String? exceptionText,
    required StackTrace? stackTrace,
  }) : super(
          message,
          key: key,
          title: title,
          time: time,
          exception: exceptionText,
          stackTrace: stackTrace,
        );

  @override
  String generateTextMessage({TimeFormat timeFormat = TimeFormat.timeAndSeconds}) {
    return fullText;
  }
}

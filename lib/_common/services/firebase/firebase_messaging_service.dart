part of 'firebase_core_service.dart';

/// Portable FCM wrapper: token + foreground local notifications + click callbacks.
/// Uses generic title/body from [RemoteMessage.notification] or data keys
/// (`title` / `body` / `event`) — no product-specific push-type mapping.
class FirebaseMessagingService {
  static const _channelId = 'high_importance_channel';
  static const _channelName = 'Important Notifications';
  static final _localNotificationsPlugin = FlutterLocalNotificationsPlugin();
  static String apnsID = '';
  static bool _isInitialized = false;
  static bool _localNotificationsReady = false;
  static Future<void>? _initializing;
  static Future<void>? _preparingNotifications;
  static Function(Map<String, dynamic>)? _onMessageClicked;

  /// Android small-icon drawable/mipmap resource name. Override before [init] if needed.
  static String androidNotificationIcon = 'ic_launcher';

  static void registerBackgroundMessageHandler() {
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  }

  static void _logIncomingMessage(String source, RemoteMessage message) {
    final payload = message.toMap();
    final sentTime = message.sentTime;
    if (sentTime != null) {
      payload['sentTime'] = sentTime.toIso8601String();
    }

    LoggerService.logInfo('FirebaseMessagingService -> incoming ($source)\n${_prettyJson(payload)}');
  }

  static String _prettyJson(Object? value) {
    try {
      return const JsonEncoder.withIndent('  ').convert(value);
    } catch (_) {
      return '$value';
    }
  }

  static int _notificationId(Map<String, dynamic> data, String? messageId) {
    final explicit = data['id']?.toString() ?? data['notification_id']?.toString() ?? '';
    if (explicit.isNotEmpty) {
      return explicit.hashCode.abs();
    }
    return (messageId ?? '').hashCode.abs();
  }

  static Future<void> init({
    required Function(String) onTokenUpdated,
    required Function(Map<String, dynamic>) onMessageClicked,
  }) async {
    LoggerService.logTrace('FirebaseMessagingService -> init()');
    _onMessageClicked = onMessageClicked;
    if (_isInitialized) {
      await _requestFcmToken(onTokenUpdated);
      return;
    }

    final initializing = _initializing;
    if (initializing != null) {
      await initializing;
      if (_isInitialized) {
        await _requestFcmToken(onTokenUpdated);
      }
      return;
    }

    final done = Completer<void>();
    _initializing = done.future;
    try {
      await _initMessaging(
        onTokenUpdated: onTokenUpdated,
        onMessageClicked: onMessageClicked,
      );
    } finally {
      if (!done.isCompleted) done.complete();
      _initializing = null;
    }
  }

  static Future<void> _initMessaging({
    required Function(String) onTokenUpdated,
    required Function(Map<String, dynamic>) onMessageClicked,
  }) async {
    final permission = await FirebaseMessaging.instance.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: true,
      sound: true,
    );

    apnsID = await FirebaseMessaging.instance.getAPNSToken() ?? '';
    LoggerService.logInfo('FirebaseMessagingService -> APNs: $apnsID');

    if (permission.authorizationStatus != AuthorizationStatus.authorized &&
        permission.authorizationStatus != AuthorizationStatus.provisional) {
      return;
    }

    _isInitialized = true;

    if (Platform.isIOS) {
      await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );
    }

    await FirebaseMessaging.instance.getAPNSToken();
    await _requestFcmToken(onTokenUpdated);

    final openedFromLocalNotification = await _initNotifications(onMessageClicked);

    FirebaseMessaging.instance.onTokenRefresh.listen(onTokenUpdated);
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      _logIncomingMessage('foreground', message);
      _showNotification(message);
    });
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      _logIncomingMessage('opened', message);
      onMessageClicked(message.data);
    });

    if (openedFromLocalNotification) return;

    final initialMessage = await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) {
      _logIncomingMessage('initial', initialMessage);
      onMessageClicked(initialMessage.data);
    }
  }

  static void _onLocalNotificationResponse(NotificationResponse response) {
    final onMessageClicked = _onMessageClicked;
    final payload = response.payload;
    if (onMessageClicked == null || payload == null) return;

    LoggerService.logTrace('FirebaseMessagingService -> local notification response');
    _deliverPayload(payload, onMessageClicked);
  }

  static Future<void> _prepareLocalNotifications() async {
    if (_localNotificationsReady) return;

    final preparing = _preparingNotifications;
    if (preparing != null) {
      await preparing;
      return;
    }

    final done = Completer<void>();
    _preparingNotifications = done.future;
    try {
      final androidSettings = AndroidInitializationSettings(androidNotificationIcon);
      final initSettings = InitializationSettings(
        android: androidSettings,
        iOS: DarwinInitializationSettings(),
      );

      await _localNotificationsPlugin.initialize(
        initSettings,
        onDidReceiveNotificationResponse: _onLocalNotificationResponse,
      );

      if (Platform.isAndroid) {
        _createNotificationChannel();
      }

      _localNotificationsReady = true;
    } finally {
      if (!done.isCompleted) done.complete();
      _preparingNotifications = null;
    }
  }

  static Future<bool> _initNotifications(Function(Map<String, dynamic>) onMessageClicked) async {
    LoggerService.logTrace('FirebaseMessagingService -> _initNotifications()');
    _onMessageClicked = onMessageClicked;
    await _prepareLocalNotifications();

    final launchDetails = await _localNotificationsPlugin.getNotificationAppLaunchDetails();
    final payload = launchDetails?.notificationResponse?.payload;
    if ((launchDetails?.didNotificationLaunchApp ?? false) && payload != null) {
      LoggerService.logTrace('FirebaseMessagingService -> notification launch payload');
      _deliverPayload(payload, onMessageClicked);
      return true;
    }

    return false;
  }

  static void _deliverPayload(
    String payload,
    Function(Map<String, dynamic>) onMessageClicked,
  ) {
    final decoded = jsonDecode(payload);
    if (decoded is Map<String, dynamic>) {
      onMessageClicked(decoded);
      return;
    }
    if (decoded is Map) {
      onMessageClicked(Map<String, dynamic>.from(decoded));
    }
  }

  static void _createNotificationChannel() {
    LoggerService.logTrace('FirebaseMessagingService -> _createNotificationChannel()');

    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      _channelId,
      _channelName,
      description: 'This channel is used for important notifications',
      importance: Importance.high,
    );

    _localNotificationsPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
  }

  static bool _systemPresentsNotification(RemoteMessage message) {
    return Platform.isIOS && message.notification != null;
  }

  static (String title, String body) _titleBody(RemoteMessage message) {
    final notification = message.notification;
    final data = message.data;
    final title = notification?.title ??
        data['title']?.toString() ??
        data['event']?.toString() ??
        '';
    final body = notification?.body ??
        data['body']?.toString() ??
        data['message']?.toString() ??
        '';
    return (title, body);
  }

  static Future<void> _showNotification(RemoteMessage message) async {
    LoggerService.logTrace('FirebaseMessagingService -> _showNotification()');
    if (_systemPresentsNotification(message)) return;

    final (title, body) = _titleBody(message);
    if (title.isEmpty && body.isEmpty) return;

    await _prepareLocalNotifications();

    final androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      importance: Importance.max,
      priority: Priority.high,
      styleInformation: BigTextStyleInformation(body.isEmpty ? title : body),
    );

    final iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    await _localNotificationsPlugin.show(
      _notificationId(message.data, message.messageId),
      title,
      body,
      NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      ),
      payload: jsonEncode(message.data),
    );
  }

  static Future<void> _requestFcmToken(Function(String) onTokenUpdated) async {
    final token = await FirebaseMessaging.instance.getToken() ?? '';
    onTokenUpdated(token);
  }

  static Future<void> revokeFcmToken() async {
    if (Firebase.apps.isNotEmpty) {
      LoggerService.logTrace('FirebaseMessagingService -> revokeFcmToken()');
      await FirebaseMessaging.instance.deleteToken();
    }
  }
}

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  LoggerService.logTrace('FirebaseMessagingService -> firebaseMessagingBackgroundHandler()');
  FirebaseMessagingService._logIncomingMessage('background', message);
  if (FirebaseMessagingService._systemPresentsNotification(message)) return;

  await FirebaseMessagingService._prepareLocalNotifications();
  final plugin = FlutterLocalNotificationsPlugin();
  final (title, body) = FirebaseMessagingService._titleBody(message);
  if (title.isEmpty && body.isEmpty) return;

  final androidDetails = AndroidNotificationDetails(
    FirebaseMessagingService._channelId,
    FirebaseMessagingService._channelName,
    importance: Importance.max,
    priority: Priority.high,
    styleInformation: BigTextStyleInformation(body.isEmpty ? title : body),
  );

  final iosDetails = DarwinNotificationDetails(
    presentAlert: true,
    presentBadge: true,
    presentSound: true,
  );

  await plugin.show(
    FirebaseMessagingService._notificationId(message.data, message.messageId),
    title,
    body,
    NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    ),
    payload: jsonEncode(message.data),
  );
}

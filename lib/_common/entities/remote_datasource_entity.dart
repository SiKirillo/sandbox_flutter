part of '../common.dart';

/// Abstract model of http request model based on [Dio] client
abstract class CustomRemoteDatasource {
  static String _apiUrl = '';
  static DioTokenEntity? _tokenData;
  static final _requestsNeedRetry = <_CustomInterceptorEntity>[];

  static set tokenData(DioTokenEntity? tokenData) {
    _tokenData = tokenData;
  }

  static DioTokenEntity? get tokenData => _tokenData;

  static String get apiUrl => _apiUrl;

  static String generateUrl(String requestURL) {
    if (_apiUrl.isEmpty) return requestURL;
    return '$_apiUrl$requestURL';
  }

  static final client = Dio(BaseOptions(
    receiveDataWhenStatusError: true,
    connectTimeout: Duration(seconds: 90),
    receiveTimeout: Duration(seconds: 90),
    sendTimeout: Duration(seconds: 90),
  ));

  /// Configures Dio client with logging and custom interceptor (token refresh, 5xx handler).
  /// Call at app start. When [apiUrl] is set, relative paths are prefixed via [generateUrl].
  static Future<void> init({
    String? apiUrl,
    Future<void> Function()? onRefreshToken,
    Future<void> Function()? onExpiredToken,
    void Function(String message)? onServerError,
  }) async {
    _apiUrl = apiUrl ?? '';
    client.interceptors.clear();
    client.interceptors.addAll([
      LoggerService.talkerDio,
      _CustomHttpInterceptor(
        onRefreshToken: onRefreshToken,
        onExpiredToken: onExpiredToken,
        onServerError: onServerError,
      ),
    ]);
  }

  /// Clears queued requests that were waiting for token refresh (e.g. on logout).
  static void clearRetryQueue() {
    _requestsNeedRetry.clear();
  }

  Future<dartz.Either<Failure, T>> get<T>({
    required String requestUrl,
    ResponseType? responseType,
    String? contentType,
    String? authToken,
    Map<String, dynamic>? header,
    Map<String, dynamic>? query,
    bool showRequestLogs = true,
    bool showResponseLogs = true,
    bool isFullUrl = false,
    Duration? receiveTimeout,
    required dartz.Either<Failure, T> Function(Response) onResponse,
  }) async {
    return _request(
      method: 'GET',
      requestUrl: requestUrl,
      responseType: responseType,
      contentType: contentType,
      authToken: authToken,
      header: header,
      query: query,
      showRequestLogs: showRequestLogs,
      showResponseLogs: showResponseLogs,
      isFullUrl: isFullUrl,
      receiveTimeout: receiveTimeout,
      body: null,
      onResponse: onResponse,
    );
  }

  Future<dartz.Either<Failure, T>> post<T>({
    required String requestUrl,
    ResponseType? responseType,
    String? contentType,
    String? authToken,
    Map<String, dynamic>? header,
    Map<String, dynamic>? query,
    bool showRequestLogs = true,
    bool showResponseLogs = true,
    bool isFullUrl = false,
    dynamic body,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    required dartz.Either<Failure, T> Function(Response) onResponse,
  }) async {
    return _request(
      method: 'POST',
      requestUrl: requestUrl,
      responseType: responseType,
      contentType: contentType,
      authToken: authToken,
      header: header,
      query: query,
      showRequestLogs: showRequestLogs,
      showResponseLogs: showResponseLogs,
      isFullUrl: isFullUrl,
      body: body,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onResponse: onResponse,
    );
  }

  Future<dartz.Either<Failure, T>> put<T>({
    required String requestUrl,
    ResponseType? responseType,
    String? contentType,
    String? authToken,
    Map<String, dynamic>? header,
    Map<String, dynamic>? query,
    bool showRequestLogs = true,
    bool showResponseLogs = true,
    bool isFullUrl = false,
    dynamic body,
    required dartz.Either<Failure, T> Function(Response) onResponse,
  }) async {
    return _request(
      method: 'PUT',
      requestUrl: requestUrl,
      responseType: responseType,
      contentType: contentType,
      authToken: authToken,
      header: header,
      query: query,
      showRequestLogs: showRequestLogs,
      showResponseLogs: showResponseLogs,
      isFullUrl: isFullUrl,
      body: body,
      onResponse: onResponse,
    );
  }

  Future<dartz.Either<Failure, T>> patch<T>({
    required String requestUrl,
    ResponseType? responseType,
    String? contentType,
    String? authToken,
    Map<String, dynamic>? header,
    Map<String, dynamic>? query,
    bool showRequestLogs = true,
    bool showResponseLogs = true,
    bool isFullUrl = false,
    dynamic body,
    required dartz.Either<Failure, T> Function(Response) onResponse,
  }) async {
    return _request(
      method: 'PATCH',
      requestUrl: requestUrl,
      responseType: responseType,
      contentType: contentType,
      authToken: authToken,
      header: header,
      query: query,
      showRequestLogs: showRequestLogs,
      showResponseLogs: showResponseLogs,
      isFullUrl: isFullUrl,
      body: body,
      onResponse: onResponse,
    );
  }

  Future<dartz.Either<Failure, T>> delete<T>({
    required String requestUrl,
    ResponseType? responseType,
    String? contentType,
    String? authToken,
    Map<String, dynamic>? header,
    Map<String, dynamic>? query,
    bool showRequestLogs = true,
    bool showResponseLogs = true,
    bool isFullUrl = false,
    dynamic body,
    required dartz.Either<Failure, T> Function(Response) onResponse,
  }) async {
    return _request(
      method: 'DELETE',
      requestUrl: requestUrl,
      responseType: responseType,
      contentType: contentType,
      authToken: authToken,
      header: header,
      query: query,
      showRequestLogs: showRequestLogs,
      showResponseLogs: showResponseLogs,
      isFullUrl: isFullUrl,
      body: body,
      onResponse: onResponse,
    );
  }

  Future<dartz.Either<Failure, T>> _request<T>({
    required String method,
    required String requestUrl,
    ResponseType? responseType,
    String? contentType,
    String? authToken,
    Map<String, dynamic>? header,
    Map<String, dynamic>? query,
    bool showRequestLogs = true,
    bool showResponseLogs = true,
    bool isFullUrl = false,
    Duration? receiveTimeout,
    dynamic body,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    required dartz.Either<Failure, T> Function(Response) onResponse,
  }) async {
    final url = isFullUrl || _apiUrl.isEmpty ? requestUrl : generateUrl(requestUrl);
    if (showRequestLogs == false) {
      LoggerService.addPathToIgnoreRequestLogs(url);
    }

    if (showResponseLogs == false) {
      LoggerService.addPathToIgnoreResponseLogs(url);
    }

    Response? response;
    final options = Options(
      method: method,
      responseType: responseType,
      contentType: contentType,
      receiveTimeout: receiveTimeout,
      headers: {
        ...?header,
        if (authToken != null) 'Authorization': 'Bearer $authToken',
      },
    );

    try {
      response = await client.request(
        url,
        data: body,
        queryParameters: query,
        options: options,
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
      );
    } on DioException catch (e) {
      return dartz.Left(_handleResponseErrors(requestUrl, method, e.response, e.type, e));
    }

    try {
      if (response.statusCode != null && response.statusCode! >= 200 && response.statusCode! <= 299) {
        return onResponse(response);
      } else {
        return dartz.Left(_handleResponseErrors(requestUrl, method, response, null));
      }
    } on Exception catch (e) {
      return dartz.Left(HttpFailure(
        message: 'errors.description.other.unknown'.tr(),
        comment: e.toString(),
      ));
    } on Error catch (e) {
      return dartz.Left(HttpFailure(
        message: 'errors.description.other.unknown'.tr(),
        comment: e.toString(),
      ));
    }
  }

  /// This method calls if something in request was wrong
  /// Your project may have a different error structure
  static Failure _handleResponseErrors(
    String requestUrl,
    String requestMethod,
    Response? response,
    DioExceptionType? errorType, [
    DioException? dioException,
  ]) {
    final statusCode = response?.statusCode;
    final serverDate = response?.headers.value('date');
    String? errorCode;
    String? errorMessage;

    final diagnosticParts = <String>[
      if (dioException != null) 'dioErrorType=${dioException.type.name}',
      if (statusCode != null) 'statusCode=$statusCode',
      if (serverDate != null) 'serverDate=$serverDate',
      if (dioException?.message != null) 'message=${dioException!.message}',
      if (dioException?.error != null) 'error=${dioException!.error}',
    ];
    final diagnosticComment = diagnosticParts.isEmpty ? null : diagnosticParts.join(', ');

    if (errorType == DioExceptionType.cancel) {
      return HttpFailure(message: 'errors.other.none'.tr(), isIgnored: true);
    }

    if (errorType == DioExceptionType.connectionTimeout ||
        errorType == DioExceptionType.sendTimeout ||
        errorType == DioExceptionType.receiveTimeout) {
      return HttpFailure(message: 'errors.http.server_errors.504'.tr(), comment: diagnosticComment);
    }

    try {
      if (response?.data is Map<String, dynamic>) {
        errorCode = response?.data['errorCode'];
        errorMessage = response?.data['errorMessage'];
      }

      if (response?.data is String) {
        final rawMessage = response?.data as String;
        errorMessage = rawMessage;
        final codeMatch = RegExp(r'^([A-Z]\d{4})\s*:').firstMatch(rawMessage);
        errorCode = codeMatch?.group(1);
      }
    } on Exception catch (e) {
      return CommonFailure(message: e.toString());
    }

    return HttpFailure.get(
      requestUrl: requestUrl,
      requestMethod: requestMethod,
      statusCode: statusCode,
      errorCode: errorCode,
      errorMessage: errorMessage,
      comment: diagnosticComment,
    );
  }
}

class _CustomInterceptorEntity {
  final DioException error;
  final ErrorInterceptorHandler handler;

  const _CustomInterceptorEntity({
    required this.error,
    required this.handler,
  });
}

class _CustomHttpInterceptor extends Interceptor {
  final Future<void> Function()? onRefreshToken;
  final Future<void> Function()? onExpiredToken;
  final void Function(String message)? onServerError;

  _CustomHttpInterceptor({
    this.onRefreshToken,
    this.onExpiredToken,
    this.onServerError,
  });

  bool _isRefreshing = false;
  bool _isBackendProcessing = false;

  String get _refreshPath {
    final base = CustomRemoteDatasource._apiUrl;
    return base.isEmpty ? '/api/auth/refresh' : '$base/api/auth/refresh';
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    if (CustomRemoteDatasource._tokenData != null && options.path != _refreshPath) {
      options.headers['Authorization'] = 'Bearer ${CustomRemoteDatasource._tokenData?.token}';
    }

    return handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) async {
    handler.next(response);
  }

  @override
  void onError(DioException error, ErrorInterceptorHandler handler) async {
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.sendTimeout ||
        error.type == DioExceptionType.receiveTimeout) {
      return handler.reject(error);
    }

    /// Access token has expired & refresh token has revoked
    if (error.response?.statusCode == 400 &&
        error.requestOptions.path == _refreshPath &&
        locator<AppBloc>().state.status == AppStatus.loggedIn) {
      locator<InAppOverlayProvider>().hide();
      if (onExpiredToken != null) {
        await onExpiredToken!();
      }

      CustomRemoteDatasource._requestsNeedRetry.clear();
      _isRefreshing = false;
      return handler.reject(DioException(requestOptions: error.requestOptions, type: DioExceptionType.cancel));
    }

    /// Access token has expired
    if (_shouldAttemptTokenRefresh(error)) {
      try {
        if (_isRefreshing) {
          CustomRemoteDatasource._requestsNeedRetry.add(_CustomInterceptorEntity(error: error, handler: handler));
          return;
        }

        CustomRemoteDatasource._requestsNeedRetry.clear();
        CustomRemoteDatasource._requestsNeedRetry.add(_CustomInterceptorEntity(error: error, handler: handler));

        _isRefreshing = true;
        if (onRefreshToken != null) {
          await onRefreshToken!();
        }

        await Future.delayed(OtherConstants.defaultDelayDuration);
        _isRefreshing = false;

        final localRequests = [...CustomRemoteDatasource._requestsNeedRetry];
        for (final retry in localRequests) {
          retry.error.requestOptions.headers['Authorization'] = 'Bearer ${CustomRemoteDatasource._tokenData?.token}';
          retry.error.requestOptions.extra['authRetried'] = true;
          CustomRemoteDatasource._requestsNeedRetry.remove(retry);

          if (CustomRemoteDatasource._tokenData?.token == null || CustomRemoteDatasource._tokenData?.token == '') {
            return handler.reject(DioException(requestOptions: error.requestOptions, type: DioExceptionType.cancel));
          }

          /// Reconstruct FormData for retry
          if (retry.error.requestOptions.data is FormData) {
            final currentFormData = retry.error.requestOptions.data as FormData;
            final updatedFormData = FormData();
            updatedFormData.fields.addAll(currentFormData.fields);
            for (final entry in currentFormData.files) {
              updatedFormData.files.add(MapEntry(entry.key, entry.value.clone()));
            }
            retry.error.requestOptions.data = updatedFormData;
          }

          try {
            LoggerService.logInfo('Retrying request: ${retry.error.requestOptions.path}');
            retry.handler.resolve(await CustomRemoteDatasource.client.fetch(retry.error.requestOptions));
          } on DioException catch (e) {
            LoggerService.logError('Retry requests failure', exception: e);
            final alreadyRetried = e.requestOptions.extra['authRetried'] == true;
            if (e.response?.statusCode != 401 || alreadyRetried) {
              return handler.next(e);
            }
          } catch (e) {
            LoggerService.logError('Retry requests failure', exception: e);
            return handler.next(error);
          }
        }
      } on Exception catch (e) {
        LoggerService.logError('Access token has expired', exception: e);
      }

      if (handler.isCompleted) {
        return;
      }
    }

    /// Backend error (5xx)
    final statusCode = error.response?.statusCode;
    if (statusCode != null && statusCode >= 500 && statusCode < 600) {
      try {
        if (_isBackendProcessing) {
          return;
        }

        _isBackendProcessing = true;
        onServerError?.call('notifications.other.backend_error'.tr());
        _isBackendProcessing = false;
        return handler.reject(error);
      } on Exception catch (e) {
        LoggerService.logError('Backend error', exception: e);
      }
    }

    if (handler.isCompleted) {
      return;
    } else {
      return handler.next(error);
    }
  }

  bool _shouldAttemptTokenRefresh(DioException error) {
    if (error.requestOptions.extra['authRetried'] == true) {
      return false;
    }

    final path = error.requestOptions.path;
    if (path.endsWith('/api/user/validation') || path.endsWith('/api/user/myid/data')) {
      return false;
    }

    return error.response?.statusCode == 401;
  }
}

/// Holds access and optional refresh token used by [CustomRemoteDatasource]
/// for Authorization headers and token refresh flow.
class DioTokenEntity {
  final String token;
  final String? refreshToken;

  const DioTokenEntity({
    required this.token,
    required this.refreshToken,
  });
}

/// Overrides to ignore bad certificate (e.g. self-signed in dev).
/// **Security:** Do not use in production; it disables certificate validation.
class CustomHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback = (X509Certificate cert, String host, int port) => true;
  }
}

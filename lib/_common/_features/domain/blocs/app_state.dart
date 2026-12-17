part of '../../../common.dart';

/// Route phase consumed by [ScreenBuilder].
///
/// [splash] stays on `/` until init finishes. [welcome] is onboarding.
/// A session expiry uses [welcome], not [loggedOut].
enum AppStatus {
  splash,
  welcome,
  loggedIn,
  loggedOut,
}

/// Immutable session state.
///
/// [copyWithForced] returns this same instance and does not clear fields.
/// [sessionExpired] sets [AppStatus.welcome]; [signOut] sets logged out.
class AppState extends CustomBlocState {
  final AppStatus status;

  const AppState({
    required this.status,
    super.isProcessing = false,
    super.isReady = false,
  });

  factory AppState.initial() {
    return AppState(
      status: AppStatus.splash,
    );
  }

  AppState signOut() {
    return AppState(
      status: AppStatus.loggedOut,
    );
  }

  AppState sessionExpired() {
    return AppState(
      status: AppStatus.welcome,
    );
  }

  @override
  AppState copyWith({
    AppStatus? status,
    bool? isProcessing,
    bool? isReady,
  }) {
    return AppState(
      status: status ?? this.status,
      isProcessing: isProcessing ?? this.isProcessing,
      isReady: isReady ?? this.isReady,
    );
  }

  @override
  AppState copyWithForced() => this;
}
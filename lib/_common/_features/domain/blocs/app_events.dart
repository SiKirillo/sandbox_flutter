part of '../../../common.dart';

/// Base type for [AppBloc] events.
///
/// [CustomBloc] drops a second event of the same runtime type while the first
/// is still running.
abstract class AppBlocEvent {}

/// Startup event dispatched by [ScreenBuilder].
///
/// Runs [AppRepository.init], then picks welcome, logged-in, or logged-out
/// from the local demo session. It does not call a backend.
class Init_AppEvent extends AppBlocEvent {}

/// Writes a new [AppStatus] onto [AppState].
///
/// [ScreenBuilder] navigates only when the status value changes.
class UpdateStatus_AppEvent extends AppBlocEvent {
  final AppStatus status;

  UpdateStatus_AppEvent({
    required this.status,
  });
}

/// Ends the in-memory session after logout.
///
/// [isSessionExpired] selects [AppState.sessionExpired], which is the welcome
/// status. Otherwise the state becomes logged out.
class Reset_AppEvent extends AppBlocEvent {
  final bool isSessionExpired;

  Reset_AppEvent({
    this.isSessionExpired = false,
  });
}

/// Clears the processing flag after [AppBloc.onError].
///
/// The error is already logged. This event does not change [AppStatus].
class HandleFailure_AppEvent extends AppBlocEvent {}
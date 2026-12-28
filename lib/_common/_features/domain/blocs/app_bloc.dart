part of '../../../common.dart';

/// Session BLoC. [ScreenBuilder] reads [AppState.status] and changes route.
///
/// [onError] hides the blocking overlay and emits [HandleFailure_AppEvent],
/// which only clears the processing flag. Status changes go through
/// [UpdateStatus_AppEvent] and [Reset_AppEvent].
class AppBloc extends CustomBloc<AppBlocEvent, AppState> {
  AppBloc(super.initialState) {
    /// Common
    on<Init_AppEvent>(_onInit);
    on<UpdateStatus_AppEvent>(_onUpdateStatus);

    /// Service
    on<Reset_AppEvent>(_onReset);
    on<HandleFailure_AppEvent>(_onHandleFailure);
  }

  @override
  void onError(Object error, StackTrace stackTrace) {
    super.onError(error, stackTrace);
    locator<InAppOverlayProvider>().hide();
    add(HandleFailure_AppEvent());
  }

  /// Common
  Future<void> _onInit(Init_AppEvent event, Emitter<AppState> emit) async {
    await locator<AppRepository>().init();
    final auth = locator<DemoAuthRepository>();
    await auth.ensureMockupAccount();
    if (!auth.isOnboardingDone) {
      locator<HealthConnectService>().resetForUserSession();
      _onUpdateStatus(UpdateStatus_AppEvent(status: AppStatus.welcome), emit);
      return;
    }

    if (auth.hasSession) {
      locator<HealthConnectService>().resetForUserSession();
      _onUpdateStatus(UpdateStatus_AppEvent(status: AppStatus.loggedIn), emit);
      return;
    }

    locator<HealthConnectService>().resetForUserSession();
    _onUpdateStatus(UpdateStatus_AppEvent(status: AppStatus.loggedOut), emit);
  }

  void _onUpdateStatus(UpdateStatus_AppEvent event, Emitter<AppState> emit) {
    emit(state.copyWith(status: event.status));
  }

  /// Service
  void _onReset(Reset_AppEvent event, Emitter<AppState> emit) {
    if (event.isSessionExpired) {
      emit(state.sessionExpired());
    } else {
      emit(state.signOut());
    }
  }

  void _onHandleFailure(HandleFailure_AppEvent event, Emitter<AppState> emit) {
    emit(state.copyWith(isProcessing: false));
  }
}

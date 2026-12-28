part of '../../demo.dart';

class LoginScreen extends StatefulWidget {
  static const routePath = '/login';

  /// When true, the form is the Account tab body and does not build its own scaffold.
  final bool embedded;
  final AccountGateIntent gateIntent;

  const LoginScreen({
    super.key,
    this.embedded = false,
    this.gateIntent = AccountGateIntent.initial,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _nameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameFocus = FocusNode();
  final _passwordFocus = FocusNode();
  bool _canSubmit = false;
  bool _busy = false;
  String? _errorText;
  String? _statusText;
  bool _statusIsError = false;
  bool _intentConsumed = false;

  @override
  void initState() {
    super.initState();
    // Mockup sign-in frame is prefilled with the demo account.
    _nameController.text = 'Alex Rivera';
    _passwordController.text = 'sandboxdemo';
    _nameController.addListener(_refreshSubmit);
    _passwordController.addListener(_refreshSubmit);
    _canSubmit = true;
    if (widget.embedded &&
        widget.gateIntent == AccountGateIntent.afterCreateAccount) {
      _statusText = 'demo.login.create_status'.tr();
      _intentConsumed = true;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _consumeGateIntent());
  }

  @override
  void didUpdateWidget(covariant LoginScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.gateIntent != oldWidget.gateIntent &&
        widget.gateIntent != AccountGateIntent.initial) {
      _intentConsumed = false;
      WidgetsBinding.instance.addPostFrameCallback((_) => _consumeGateIntent());
    }
  }

  @override
  void dispose() {
    _nameController.removeListener(_refreshSubmit);
    _passwordController.removeListener(_refreshSubmit);
    _nameController.dispose();
    _passwordController.dispose();
    _nameFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  void _refreshSubmit() {
    final next =
        _nameController.text.trim().isNotEmpty &&
        _passwordController.text.isNotEmpty;
    if (next == _canSubmit && _errorText == null && _statusText == null) {
      return;
    }
    setState(() {
      _canSubmit = next;
      _errorText = null;
      if (next && _statusIsError) {
        _statusText = null;
        _statusIsError = false;
      }
    });
  }

  Future<void> _guard(Future<void> Function() action) async {
    if (_busy) {
      return;
    }
    setState(() => _busy = true);
    try {
      await action();
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  void _consumeGateIntent() {
    if (!mounted || !widget.embedded) {
      return;
    }
    if (widget.gateIntent != AccountGateIntent.afterCreateAccount) {
      return;
    }
    if (!_intentConsumed) {
      _intentConsumed = true;
      setState(() {
        _statusText = 'demo.login.create_status'.tr();
        _statusIsError = false;
      });
    }
    _focusName();
  }

  void _focusName() {
    _nameFocus.requestFocus();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      final fieldContext = _nameFocus.context;
      if (fieldContext == null) {
        return;
      }
      Scrollable.ensureVisible(
        fieldContext,
        alignment: 0.15,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : OtherConstants.defaultAnimationDuration,
      );
    });
  }

  void _showEmptyStatus() {
    setState(() {
      _statusText = 'demo.login.empty_status'.tr();
      _statusIsError = true;
    });
    if (_nameController.text.trim().isEmpty) {
      _focusName();
      return;
    }
    _passwordFocus.requestFocus();
  }

  void _onCreateAccountLink() {
    if (_busy) {
      return;
    }
    if (!widget.embedded) {
      AppNavigation.push(RegistrationScreen.routePath);
      return;
    }
    setState(() {
      _statusText = 'demo.login.create_status'.tr();
      _statusIsError = false;
    });
    _focusName();
  }

  Future<void> _onLogin() {
    if (widget.embedded && !_canSubmit) {
      _showEmptyStatus();
      return Future.value();
    }
    return _guard(() async {
      final name = _nameController.text.trim();
      final error = await locator<DemoAuthRepository>().login(
        name: _nameController.text,
        password: _passwordController.text,
      );
      if (error != null) {
        final message = error.messageKey.tr();
        if (mounted) {
          setState(() => _errorText = message);
        }
        locator<InAppNotificationProvider>().addNotification(
          InAppNotificationData.warning(message: message),
        );
        return;
      }

      if (widget.embedded) {
        locator<InAppNotificationProvider>().addNotification(
          InAppNotificationData.success(
            title: 'demo.account.signed_in_title'.tr(),
            message: 'demo.account.signed_in_body'.tr(
              namedArgs: {'name': name.isEmpty ? 'Alex Rivera' : name},
            ),
            isImportant: true,
          ),
        );
      }
      locator<HealthConnectService>().resetForUserSession();
      locator<AppBloc>().add(UpdateStatus_AppEvent(status: AppStatus.loggedIn));
    });
  }

  Future<void> _onGuest() {
    return _guard(() async {
      await locator<DemoAuthRepository>().signInAsGuest();
      locator<HealthConnectService>().resetForUserSession();
      if (widget.embedded) {
        locator<InAppNotificationProvider>().addNotification(
          InAppNotificationData.success(
            title: 'demo.account.guest_session_title'.tr(),
            message: 'demo.account.guest_session_body'.tr(),
            isImportant: true,
          ),
        );
      }
      locator<AppBloc>().add(UpdateStatus_AppEvent(status: AppStatus.loggedIn));
    });
  }

  CustomButtonOptions get _buttonOptions =>
      widget.embedded ? demoGalleryButtonOptions : demoShellButtonOptions;

  List<Widget> _formChildren(BuildContext context) {
    final titleStyle = widget.embedded
        ? TextTypography.bold30().copyWith(color: PaletteColors.text())
        : TextTypography.semiBold32().copyWith(color: PaletteColors.text());
    return [
      SizedBox(height: widget.embedded ? 24.0 : 32.0),
      CustomText(
        text: 'demo.login.title'.tr(),
        style: titleStyle,
        maxLines: 2,
        isVerticalCentered: false,
      ),
      SizedBox(height: widget.embedded ? 7.0 : 8.0),
      _authLead(),
      SizedBox(height: widget.embedded ? 24.0 : 32.0),
      CustomTextInputField(
        controller: _nameController,
        focusNode: _nameFocus,
        nextFocusNode: _passwordFocus,
        labelText: 'demo.auth.name'.tr(),
        hintText: 'demo.auth.name_hint'.tr(),
        inputAction: TextInputAction.next,
        options: CustomInputFieldOptions(allowSpaces: true),
      ),
      SizedBox(height: widget.embedded ? 14.0 : 16.0),
      CustomTextInputField(
        controller: _passwordController,
        focusNode: _passwordFocus,
        labelText: 'demo.auth.password'.tr(),
        hintText: 'demo.auth.password_hint'.tr(),
        isProtectedField: true,
        errorText: _errorText,
        onFieldSubmitted: (_) {
          if (_busy) {
            return;
          }
          if (widget.embedded || _canSubmit) {
            _onLogin();
          }
        },
      ),
      if (widget.embedded) ...[
        SizedBox(height: 14.0),
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 18.0),
          child: _statusText == null
              ? const SizedBox.shrink()
              : CustomText(
                  text: _statusText!,
                  style: TextTypography.regular12().copyWith(
                    height: 1.4,
                    color: _statusIsError
                        ? PaletteColors.textRed()
                        : PaletteColors.textGray(),
                  ),
                  maxLines: 3,
                  isVerticalCentered: false,
                ),
        ),
        SizedBox(height: 2.0),
      ] else
        SizedBox(height: 24.0),
      // Mockup always: Sign in → Continue as guest → Create account link.
      CustomButton(
        content: 'demo.login.submit'.tr(),
        onTap: _onLogin,
        isDisabled: widget.embedded ? _busy : (!_canSubmit || _busy),
        isLoading: _busy,
        options: _buttonOptions,
      ),
      SizedBox(height: 8.0),
      CustomButton(
        content: 'demo.auth.guest'.tr(),
        onTap: _onGuest,
        isDisabled: _busy,
        options: _buttonOptions.copyWith(
          variant: CustomButtonVariant.secondary,
        ),
      ),
      SizedBox(height: 6.0),
      Center(child: _createAccountLink()),
      // Mockup `.session-note` under the form.
      Padding(
        padding: const EdgeInsets.only(top: 22.0),
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: PaletteColors.text125())),
          ),
          child: Padding(
            padding: const EdgeInsets.only(top: 14.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 6.0,
                  height: 6.0,
                  margin: const EdgeInsets.only(top: 4.0),
                  decoration: BoxDecoration(
                    color: PaletteColors.textOrange(),
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: 8.0),
                Expanded(
                  child: CustomText(
                    text: 'demo.account.session_note'.tr(),
                    style: TextTypography.regular12().copyWith(
                      fontSize: 11.0,
                      height: 1.45,
                      color: PaletteColors.textGray(),
                    ),
                    maxLines: 3,
                    isVerticalCentered: false,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ];
  }

  Widget _authLead() {
    final style = TextTypography.regular16().copyWith(
      height: 1.45,
      color: PaletteColors.textAlternative(),
    );
    final lead = CustomText(
      text: 'demo.login.description'.tr(),
      style: style,
      maxLines: 4,
      isVerticalCentered: false,
    );
    if (!widget.embedded) {
      return lead;
    }
    // Mockup `.auth-sub` wraps at 29ch.
    final maxWidth = '0'.calculateSize(style: style).width * 29;
    return Align(
      alignment: Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: lead,
      ),
    );
  }

  Widget _createAccountLink() {
    final link = CustomHyperlinkButton(
      content: widget.embedded
          ? 'demo.account.create'.tr()
          : 'demo.login.create_account'.tr(),
      onTap: _busy ? () {} : _onCreateAccountLink,
    );
    if (!widget.embedded) {
      return link;
    }
    return PressRippleHost(
      borderRadius: BorderRadius.circular(12.0),
      child: link,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.embedded) {
      return ScaffoldWrapper(
        options: ScaffoldWrapperOptions(
          contentPadding: shellBodyPadding(context),
          safeArea: const [SafeAreaType.top],
          backgroundColor: PaletteColors.scaffold(),
        ),
        child: ListView(
          children: [
            DemoBrandTop(
              trailing: CustomText(
                text: 'demo.nav.account'.tr().toUpperCase(),
                style: _accountMicroStyle(),
              ),
            ),
            ..._formChildren(context),
            DemoSectionHead(
              title: 'demo.account.on_device'.tr(),
              margin: EdgeInsets.only(top: 22.0, bottom: 8.0),
              titleStyle: _accountSectionMicroStyle(),
            ),
            DemoSurfaceTile(
              title: 'demo.account.guest_marker'.tr(),
              subtitle: 'demo.account.guest_marker_hint'.tr(),
            ),
            DemoSurfaceTile(
              title: 'demo.auth.password'.tr(),
              subtitle: 'demo.account.password_hint'.tr(),
            ),
            DemoSurfaceTile(
              title: 'demo.account.create'.tr(),
              subtitle: 'demo.account.create_hint'.tr(),
            ),
            const DemoLanguagePreferences(),
          ],
        ),
      );
    }

    return ScaffoldWrapper(
      options: ScaffoldWrapperOptions(
        contentPadding: EdgeInsets.fromLTRB(24.0, 24.0, 24.0, 24.0),
        safeArea: [SafeAreaType.top, SafeAreaType.bottom],
        backgroundColor: PaletteColors.scaffold(),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: _formChildren(context),
              ),
            ),
          );
        },
      ),
    );
  }
}

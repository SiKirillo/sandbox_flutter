part of '../../demo.dart';

class LoginScreen extends StatefulWidget {
  static const routePath = '/login';

  /// When true, the form is the Account tab body and does not build its own scaffold.
  final bool embedded;

  const LoginScreen({super.key, this.embedded = false});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _nameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _canSubmit = false;
  bool _busy = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    // Mockup sign-in frame is prefilled with the demo account.
    _nameController.text = 'Alex Rivera';
    _passwordController.text = 'sandboxdemo';
    _nameController.addListener(_refreshSubmit);
    _passwordController.addListener(_refreshSubmit);
    _canSubmit = true;
  }

  @override
  void dispose() {
    _nameController.removeListener(_refreshSubmit);
    _passwordController.removeListener(_refreshSubmit);
    _nameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _refreshSubmit() {
    final next =
        _nameController.text.trim().isNotEmpty &&
        _passwordController.text.isNotEmpty;
    if (next == _canSubmit && _errorText == null) {
      return;
    }
    setState(() {
      _canSubmit = next;
      _errorText = null;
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

  Future<void> _onLogin() {
    return _guard(() async {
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

      locator<AppBloc>().add(UpdateStatus_AppEvent(status: AppStatus.loggedIn));
    });
  }

  Future<void> _onGuest() {
    return _guard(() async {
      await locator<DemoAuthRepository>().signInAsGuest();
      locator<AppBloc>().add(UpdateStatus_AppEvent(status: AppStatus.loggedIn));
    });
  }

  void _onRegister() {
    AppNavigation.push(RegistrationScreen.routePath);
  }

  List<Widget> _formChildren(BuildContext context) {
    return [
      SizedBox(height: widget.embedded ? 28.0 : 32.0),
      CustomText(
        text: 'demo.login.title'.tr(),
        style: TextTypography.semiBold32().copyWith(
          color: PaletteColors.text(),
        ),
        maxLines: 2,
        isVerticalCentered: false,
      ),
      SizedBox(height: 8.0),
      CustomText(
        text: 'demo.login.description'.tr(),
        style: TextTypography.regular16().copyWith(
          height: 1.45,
          color: PaletteColors.textAlternative(),
        ),
        maxLines: 4,
        isVerticalCentered: false,
      ),
      SizedBox(height: 32.0),
      CustomTextInputField(
        controller: _nameController,
        labelText: 'demo.auth.name'.tr(),
        hintText: 'demo.auth.name_hint'.tr(),
        inputAction: TextInputAction.next,
        options: CustomInputFieldOptions(allowSpaces: true),
      ),
      SizedBox(height: 16.0),
      CustomTextInputField(
        controller: _passwordController,
        labelText: 'demo.auth.password'.tr(),
        hintText: 'demo.auth.password_hint'.tr(),
        isProtectedField: true,
        errorText: _errorText,
        onFieldSubmitted: (_) {
          if (_canSubmit && !_busy) {
            _onLogin();
          }
        },
      ),
      SizedBox(height: 24.0),
      // Mockup always: Sign in → Continue as guest → Create account link.
      CustomButton(
        content: 'demo.login.submit'.tr(),
        onTap: _onLogin,
        isDisabled: !_canSubmit || _busy,
        isLoading: _busy,
        options: demoShellButtonOptions,
      ),
      SizedBox(height: 8.0),
      CustomButton(
        content: 'demo.auth.guest'.tr(),
        onTap: _onGuest,
        isDisabled: _busy,
        options: demoShellButtonOptions.copyWith(
          variant: CustomButtonVariant.secondary,
        ),
      ),
      SizedBox(height: 6.0),
      Center(
        child: CustomHyperlinkButton(
          content: 'demo.login.create_account'.tr(),
          onTap: _busy ? () {} : _onRegister,
        ),
      ),
      // Mockup `.session-note` under the form.
      Padding(
        padding: const EdgeInsets.only(top: 22.0),
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(color: PaletteColors.text125()),
            ),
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
                style: TextTypography.mono(
                  letterSpacing: 1.2,
                  color: PaletteColors.textGray(),
                ),
              ),
            ),
            ..._formChildren(context),
            DemoSectionHead(
              title: 'demo.account.on_device'.tr(),
              margin: EdgeInsets.only(top: 22.0, bottom: 8.0),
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
              title: 'demo.login.create_account'.tr(),
              subtitle: 'demo.account.create_hint'.tr(),
            ),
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

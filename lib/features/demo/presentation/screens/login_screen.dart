part of '../../demo.dart';

class LoginScreen extends StatefulWidget {
  static const routePath = '/login';

  const LoginScreen({super.key});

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
    _nameController.addListener(_refreshSubmit);
    _passwordController.addListener(_refreshSubmit);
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

  @override
  Widget build(BuildContext context) {
    return ScaffoldWrapper(
      options: ScaffoldWrapperOptions(
        contentPadding: EdgeInsets.fromLTRB(24.0, 24.0, 24.0, 24.0),
        safeArea: [SafeAreaType.top, SafeAreaType.bottom],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(height: 32.0),
                  CustomText(
                    text: 'demo.login.title'.tr(),
                    style: TextTypography.semiBold32().copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                    maxLines: 2,
                    isVerticalCentered: false,
                  ),
                  SizedBox(height: 8.0),
                  CustomText(
                    text: 'demo.login.description'.tr(),
                    style: TextTypography.regular16().copyWith(
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.72),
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
                  if (locator<DemoAuthRepository>().hasAccounts) ...[
                    CustomButton(
                      content: 'demo.login.submit'.tr(),
                      onTap: _onLogin,
                      isDisabled: !_canSubmit || _busy,
                    ),
                    SizedBox(height: 8.0),
                    CustomButton(
                      content: 'demo.auth.guest'.tr(),
                      onTap: _onGuest,
                      isDisabled: _busy,
                      options: CustomButtonOptions(
                        variant: CustomButtonVariant.secondary,
                      ),
                    ),
                    SizedBox(height: 24.0),
                    Center(
                      child: CustomHyperlinkButton(
                        content: 'demo.login.create_account'.tr(),
                        onTap: _busy ? () {} : _onRegister,
                      ),
                    ),
                  ] else ...[
                    CustomButton(
                      content: 'demo.login.create_account'.tr(),
                      onTap: _onRegister,
                      isDisabled: _busy,
                    ),
                    SizedBox(height: 8.0),
                    CustomButton(
                      content: 'demo.auth.guest'.tr(),
                      onTap: _onGuest,
                      isDisabled: _busy,
                      options: CustomButtonOptions(
                        variant: CustomButtonVariant.secondary,
                      ),
                    ),
                    SizedBox(height: 8.0),
                    CustomButton(
                      content: 'demo.login.submit'.tr(),
                      onTap: _onLogin,
                      isDisabled: !_canSubmit || _busy,
                      options: CustomButtonOptions(
                        variant: CustomButtonVariant.secondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

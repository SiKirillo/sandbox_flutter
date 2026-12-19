part of '../../demo.dart';

class RegistrationScreen extends StatefulWidget {
  static const routePath = '/register';

  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _nameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _canSubmit = false;
  bool _busy = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _nameController.addListener(_refreshSubmit);
    _passwordController.addListener(_refreshSubmit);
    _confirmController.addListener(_refreshSubmit);
  }

  @override
  void dispose() {
    _nameController.removeListener(_refreshSubmit);
    _passwordController.removeListener(_refreshSubmit);
    _confirmController.removeListener(_refreshSubmit);
    _nameController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _refreshSubmit() {
    final next =
        _nameController.text.trim().isNotEmpty &&
        _passwordController.text.isNotEmpty &&
        _confirmController.text.isNotEmpty;
    if (next == _canSubmit && _errorText == null) {
      return;
    }
    setState(() {
      _canSubmit = next;
      _errorText = null;
    });
  }

  Future<void> _onRegister() async {
    if (_busy) {
      return;
    }
    setState(() => _busy = true);
    try {
      final error = await locator<DemoAuthRepository>().register(
        name: _nameController.text,
        password: _passwordController.text,
        confirmPassword: _confirmController.text,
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
      AppNavigation.go(HomeScreen.routePath);
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ScaffoldWrapper(
      appBar: CustomAppBar(
        content: 'demo.register.title'.tr(),
        leading: SizedBox.shrink(),
        onGoBack: () => AppRouter.configs.pop(),
        options: CustomAppBarOptions(
          withBackButton: true,
          backgroundColor: PaletteColors.scaffold(),
          contentStyle: TextTypography.semiBold14().copyWith(
            color: PaletteColors.text(),
          ),
        ),
      ),
      options: ScaffoldWrapperOptions(
        contentPadding: EdgeInsets.fromLTRB(24.0, 8.0, 24.0, 24.0),
        safeArea: [SafeAreaType.bottom],
        backgroundColor: PaletteColors.scaffold(),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CustomText(
                    text: 'demo.register.description'.tr(),
                    style: TextTypography.regular16().copyWith(
                      color: PaletteColors.textAlternative(),
                    ),
                    maxLines: 4,
                    isVerticalCentered: false,
                  ),
                  SizedBox(height: 24.0),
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
                    inputAction: TextInputAction.next,
                  ),
                  SizedBox(height: 16.0),
                  CustomTextInputField(
                    controller: _confirmController,
                    labelText: 'demo.register.confirm'.tr(),
                    hintText: 'demo.auth.password_hint'.tr(),
                    isProtectedField: true,
                    errorText: _errorText,
                    onFieldSubmitted: (_) {
                      if (_canSubmit && !_busy) {
                        _onRegister();
                      }
                    },
                  ),
                  SizedBox(height: 8.0),
                  CustomText(
                    text: 'demo.register.password_rule'.tr(),
                    style: TextTypography.regular12().copyWith(
                      color: PaletteColors.textGray(),
                    ),
                    maxLines: 2,
                    isVerticalCentered: false,
                  ),
                  SizedBox(height: 24.0),
                  CustomButton(
                    content: 'demo.register.submit'.tr(),
                    onTap: _onRegister,
                    isDisabled: !_canSubmit || _busy,
                    options: demoShellButtonOptions,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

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
  final _nameFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _confirmFocus = FocusNode();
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
    _nameFocus.dispose();
    _passwordFocus.dispose();
    _confirmFocus.dispose();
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
      options: ScaffoldWrapperOptions(
        contentPadding: EdgeInsets.fromLTRB(16.0, 8.0, 16.0, 24.0),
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
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: GestureDetector(
                      onTap: () => AppRouter.configs.pop(),
                      behavior: HitTestBehavior.opaque,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          minHeight: 48.0,
                          minWidth: 48.0,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SvgPicture.asset(
                              ImageConstants.cameraBack,
                              width: 18.0,
                              height: 18.0,
                              colorFilter: ColorFilter.mode(
                                PaletteColors.textSoft(),
                                BlendMode.srcIn,
                              ),
                            ),
                            SizedBox(width: 5.0),
                            CustomText(
                              text: 'demo.register.back'.tr(),
                              style: TextTypography.medium14().copyWith(
                                color: PaletteColors.textSoft(),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 8.0),
                  CustomText(
                    text: 'demo.register.title'.tr(),
                    style: TextTypography.bold30().copyWith(
                      color: PaletteColors.text(),
                    ),
                    maxLines: 2,
                    isVerticalCentered: false,
                  ),
                  SizedBox(height: 12.0),
                  CustomText(
                    text: 'demo.register.description'.tr(),
                    style: TextTypography.regular16().copyWith(
                      height: 1.45,
                      color: PaletteColors.textAlternative(),
                    ),
                    maxLines: 4,
                    isVerticalCentered: false,
                  ),
                  SizedBox(height: 14.0),
                  CustomTextInputField(
                    controller: _nameController,
                    focusNode: _nameFocus,
                    nextFocusNode: _passwordFocus,
                    labelText: 'demo.auth.name'.tr(),
                    hintText: 'demo.auth.name_hint'.tr(),
                    inputAction: TextInputAction.next,
                    options: CustomInputFieldOptions(allowSpaces: true),
                  ),
                  SizedBox(height: 14.0),
                  CustomTextInputField(
                    controller: _passwordController,
                    focusNode: _passwordFocus,
                    nextFocusNode: _confirmFocus,
                    labelText: 'demo.auth.password'.tr(),
                    hintText: 'demo.auth.password_hint'.tr(),
                    isProtectedField: true,
                    inputAction: TextInputAction.next,
                    options: CustomInputFieldOptions(showPasswordToggle: false),
                  ),
                  SizedBox(height: 14.0),
                  CustomTextInputField(
                    controller: _confirmController,
                    focusNode: _confirmFocus,
                    labelText: 'demo.register.confirm'.tr(),
                    hintText: 'demo.auth.password_hint'.tr(),
                    isProtectedField: true,
                    options: CustomInputFieldOptions(showPasswordToggle: false),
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
                    options: demoGalleryButtonOptions,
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

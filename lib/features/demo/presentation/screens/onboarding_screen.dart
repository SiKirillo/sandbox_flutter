part of '../../demo.dart';

class OnboardingScreen extends StatefulWidget {
  static const routePath = '/onboarding';

  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _index = 0;
  bool _busy = false;

  static const _pageCount = 3;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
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

  Future<void> _finishToLogin() {
    return _guard(() async {
      final auth = locator<DemoAuthRepository>();
      await auth.clearSession();
      await auth.markOnboardingDone();
      locator<HealthConnectService>().resetForUserSession();
      locator<AppBloc>().add(
        UpdateStatus_AppEvent(status: AppStatus.loggedOut),
      );
    });
  }

  Future<void> _continueAsGuest() {
    return _guard(() async {
      final auth = locator<DemoAuthRepository>();
      await auth.markOnboardingDone();
      await auth.signInAsGuest();
      locator<HealthConnectService>().resetForUserSession();
      locator<AppBloc>().add(UpdateStatus_AppEvent(status: AppStatus.loggedIn));
    });
  }

  void _onNext() {
    if (_busy) {
      return;
    }
    if (_index >= _pageCount - 1) {
      _finishToLogin();
      return;
    }

    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion) {
      _controller.jumpToPage(_index + 1);
      return;
    }

    _controller.nextPage(
      duration: OtherConstants.defaultAnimationDuration,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ScaffoldWrapper(
      onPopInvoked: (didPop, _) {
        if (didPop || _index == 0) {
          return;
        }
        if (MediaQuery.disableAnimationsOf(context)) {
          _controller.jumpToPage(_index - 1);
          return;
        }
        _controller.previousPage(
          duration: OtherConstants.defaultAnimationDuration,
          curve: Curves.easeOutCubic,
        );
      },
      options: ScaffoldWrapperOptions(
        isCanPop: _index == 0,
        contentPadding: EdgeInsets.fromLTRB(16.0, 18.0, 16.0, 24.0),
        safeArea: [SafeAreaType.top, SafeAreaType.bottom],
        backgroundColor: PaletteColors.scaffold(),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _OnboardingBrandTop(),
          Expanded(
            child: PageView(
              controller: _controller,
              onPageChanged: (value) => setState(() => _index = value),
              children: [
                _OnboardingPage(
                  titleKey: 'demo.onboarding.page1_title',
                  bodyKey: 'demo.onboarding.page1_body',
                  panel: _OnboardingPanel.action,
                  icon: ImageConstants.tabWidgets,
                  footer: _buildFooter(isLast: false),
                ),
                _OnboardingPage(
                  titleKey: 'demo.onboarding.page2_title',
                  bodyKey: 'demo.onboarding.page2_body',
                  panel: _OnboardingPanel.surface,
                  icon: ImageConstants.slidersHorizontal,
                  footer: _buildFooter(isLast: false),
                ),
                _OnboardingPage(
                  titleKey: 'demo.onboarding.page3_title',
                  bodyKey: 'demo.onboarding.page3_body',
                  panel: _OnboardingPanel.action,
                  icon: ImageConstants.lock,
                  footer: _buildFooter(isLast: true),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter({required bool isLast}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(height: 24.0),
        Center(
          child: CustomPageIndicator(index: _index, count: _pageCount),
        ),
        SizedBox(height: 24.0),
        CustomButton(
          content: isLast ? 'demo.onboarding.start'.tr() : 'button.next'.tr(),
          onTap: _onNext,
          isDisabled: _busy,
          options: demoGalleryButtonOptions,
        ),
        SizedBox(height: 8.0),
        if (isLast)
          CustomButton(
            content: 'demo.auth.guest'.tr(),
            onTap: _continueAsGuest,
            isDisabled: _busy,
            options: demoGalleryButtonOptions.copyWith(
              variant: CustomButtonVariant.secondary,
            ),
          )
        else
          CustomButton(
            content: 'demo.onboarding.skip'.tr(),
            onTap: _finishToLogin,
            isDisabled: _busy,
            options: demoGalleryButtonOptions.copyWith(
              variant: CustomButtonVariant.secondary,
            ),
          ),
      ],
    );
  }
}

class _OnboardingBrandTop extends StatelessWidget {
  const _OnboardingBrandTop();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 28.0,
      child: Row(
        children: [
          Container(
            width: 28.0,
            height: 28.0,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: PaletteColors.button(CustomButtonVariant.primary),
              borderRadius: BorderRadius.circular(8.0),
            ),
            child: CustomText(
              text: 'FS',
              style: TextTypography.semiBold12().copyWith(
                fontSize: 11.0,
                fontWeight: FontWeight.w700,
                height: 1.0,
                color: PaletteColors.buttonContent(CustomButtonVariant.primary),
              ),
            ),
          ),
          SizedBox(width: 8.0),
          Expanded(
            child: CustomText(
              text: EnvironmentConstants.appName,
              style: TextTypography.semiBold14().copyWith(
                height: 1.2,
                color: PaletteColors.text(),
              ),
              maxLines: 1,
              isVerticalCentered: false,
            ),
          ),
          CustomText(
            text: 'demo.onboarding.eyebrow'.tr().toUpperCase(),
            style: _homeMicroStyle(),
          ),
        ],
      ),
    );
  }
}

enum _OnboardingPanel { action, surface }

class _OnboardingPage extends StatelessWidget {
  final String titleKey;
  final String bodyKey;
  final _OnboardingPanel panel;
  final String icon;
  final Widget footer;

  const _OnboardingPage({
    required this.titleKey,
    required this.bodyKey,
    required this.panel,
    required this.icon,
    required this.footer,
  });

  @override
  Widget build(BuildContext context) {
    final panelColor = switch (panel) {
      _OnboardingPanel.action => PaletteColors.navBarItemActive().withValues(
        alpha: 0.12,
      ),
      _OnboardingPanel.surface => PaletteColors.navBar(),
    };

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 28.0),
          SizedBox(
            height: 280.0,
            width: double.infinity,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: panelColor,
                borderRadius: BorderRadius.circular(28.0),
              ),
              child: Center(
                child: SvgPicture.asset(
                  icon,
                  width: 72.0,
                  height: 72.0,
                  colorFilter: ColorFilter.mode(
                    PaletteColors.accentSoft(),
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(height: 28.0),
          CustomText(
            text: titleKey.tr(),
            style: TextTypography.semiBold32().copyWith(
              color: PaletteColors.text(),
            ),
            maxLines: 3,
            isVerticalCentered: false,
          ),
          SizedBox(height: 12.0),
          CustomText(
            text: bodyKey.tr(),
            style: TextTypography.regular16().copyWith(
              height: 1.45,
              color: PaletteColors.textAlternative(),
            ),
            maxLines: 6,
            isVerticalCentered: false,
          ),
          footer,
        ],
      ),
    );
  }
}

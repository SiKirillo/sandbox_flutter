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

    _controller.nextPage(
      duration: OtherConstants.defaultAnimationDuration,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _index == _pageCount - 1;

    return ScaffoldWrapper(
      onPopInvoked: (didPop, _) {
        if (didPop || _index == 0) {
          return;
        }
        _controller.previousPage(
          duration: OtherConstants.defaultAnimationDuration,
          curve: Curves.easeOutCubic,
        );
      },
      options: ScaffoldWrapperOptions(
        isCanPop: _index == 0,
        contentPadding: EdgeInsets.fromLTRB(24.0, 16.0, 24.0, 24.0),
        safeArea: [SafeAreaType.top, SafeAreaType.bottom],
        backgroundColor: PaletteColors.scaffold(),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: PageView(
              controller: _controller,
              onPageChanged: (value) => setState(() => _index = value),
              children: const [
                _OnboardingPage(
                  titleKey: 'demo.onboarding.page1_title',
                  bodyKey: 'demo.onboarding.page1_body',
                  panel: _OnboardingPanel.action,
                  icon: Icons.widgets_outlined,
                ),
                _OnboardingPage(
                  titleKey: 'demo.onboarding.page2_title',
                  bodyKey: 'demo.onboarding.page2_body',
                  panel: _OnboardingPanel.surface,
                  icon: Icons.apps_outlined,
                ),
                _OnboardingPage(
                  titleKey: 'demo.onboarding.page3_title',
                  bodyKey: 'demo.onboarding.page3_body',
                  panel: _OnboardingPanel.action,
                  icon: Icons.lock_outline,
                ),
              ],
            ),
          ),
          SizedBox(height: 24.0),
          Center(
            child: CustomPageIndicator(index: _index, count: _pageCount),
          ),
          SizedBox(height: 24.0),
          CustomButton(
            content: isLast ? 'demo.onboarding.start'.tr() : 'button.next'.tr(),
            onTap: _onNext,
            isDisabled: _busy,
          ),
          SizedBox(height: 8.0),
          if (isLast)
            CustomButton(
              content: 'demo.auth.guest'.tr(),
              onTap: _continueAsGuest,
              isDisabled: _busy,
              options: CustomButtonOptions(
                variant: CustomButtonVariant.secondary,
              ),
            )
          else
            CustomButton(
              content: 'demo.onboarding.skip'.tr(),
              onTap: _finishToLogin,
              isDisabled: _busy,
              options: CustomButtonOptions(
                variant: CustomButtonVariant.secondary,
              ),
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
  final IconData icon;

  const _OnboardingPage({
    required this.titleKey,
    required this.bodyKey,
    required this.panel,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final panelColor = switch (panel) {
      _OnboardingPanel.action => PaletteColors.scaffoldGreen().withValues(
        alpha: 0.12,
      ),
      _OnboardingPanel.surface => PaletteColors.navBar(),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: panelColor,
              borderRadius: BorderRadius.circular(28.0),
            ),
            child: Center(
              child: Icon(icon, size: 72.0, color: PaletteColors.textGreen()),
            ),
          ),
        ),
        SizedBox(height: 32.0),
        CustomText(
          text: titleKey.tr(),
          style: TextTypography.semiBold32().copyWith(
            color: Theme.of(context).colorScheme.onSurface,
          ),
          maxLines: 3,
          isVerticalCentered: false,
        ),
        SizedBox(height: 12.0),
        CustomText(
          text: bodyKey.tr(),
          style: TextTypography.regular16().copyWith(
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.72),
          ),
          maxLines: 6,
          isVerticalCentered: false,
        ),
      ],
    );
  }
}

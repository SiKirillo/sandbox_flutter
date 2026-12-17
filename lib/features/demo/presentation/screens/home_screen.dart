part of '../../demo.dart';

class HomeScreen extends StatelessWidget {
  static const routePath = '/home';

  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = locator<DemoAuthRepository>();
    final name = auth.displayName;
    final greeting = name == null
        ? 'demo.home.guest_hello'.tr()
        : 'demo.home.hello'.tr(namedArgs: {'name': name});

    return ScaffoldWrapper(
      appBar: CustomAppBar(content: EnvironmentConstants.appName),
      options: ScaffoldWrapperOptions(
        contentPadding: EdgeInsets.fromLTRB(24.0, 8.0, 24.0, 24.0),
        safeArea: [SafeAreaType.bottom],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CustomText(
            text: greeting,
            style: TextTypography.semiBold24().copyWith(
              color: Theme.of(context).colorScheme.onSurface,
            ),
            maxLines: 2,
            isVerticalCentered: false,
          ),
          SizedBox(height: 8.0),
          CustomText(
            text: 'demo.home.subtitle'.tr(),
            style: TextTypography.regular16().copyWith(
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.72),
            ),
            maxLines: 3,
            isVerticalCentered: false,
          ),
          SizedBox(height: 24.0),
          Expanded(
            child: ListView(
              children: [
                _HomeEntry(
                  title: 'demo.home.camera'.tr(),
                  subtitle: 'demo.home.camera_hint'.tr(),
                  onTap: () => AppNavigation.push(CameraScreen.routePath),
                ),
                _HomeEntry(
                  title: 'demo.home.scanner'.tr(),
                  subtitle: 'demo.home.scanner_hint'.tr(),
                  onTap: () => AppNavigation.push(ScannerScreen.routePath),
                ),
                _HomeEntry(
                  title: 'demo.home.logger'.tr(),
                  subtitle: 'demo.home.logger_hint'.tr(),
                  onTap: () => AppNavigation.push(LoggerScreen.routePath),
                ),
                _HomeEntry(
                  title: 'demo.home.health'.tr(),
                  subtitle: 'demo.home.health_hint'.tr(),
                  onTap: () =>
                      AppNavigation.push(HealthConnectScreen.routePath),
                ),
                _HomeEntry(
                  title: 'demo.home.widgets'.tr(),
                  subtitle: 'demo.home.widgets_hint'.tr(),
                  onTap: () =>
                      AppNavigation.push(WidgetGalleryScreen.routePath),
                ),
              ],
            ),
          ),
          SizedBox(height: 16.0),
          if (auth.isGuest) ...[
            CustomButton(
              content: 'demo.login.create_account'.tr(),
              onTap: () => AppNavigation.push(RegistrationScreen.routePath),
            ),
            SizedBox(height: 8.0),
          ],
          CustomButton(
            content: 'button.logout'.tr(),
            onTap: () => locator<AppRepository>().logout(),
            options: CustomButtonOptions(
              variant: CustomButtonVariant.secondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeEntry extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _HomeEntry({
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.0),
      child: CustomListTile(
        title: title,
        subtitle: subtitle,
        trailing: Icon(Icons.chevron_right, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5)),
        options: CustomListTileOptions(
          padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          borderRadius: BorderRadius.circular(16.0),
          backgroundColor: PaletteColors.navBar(),
        ),
        onTap: onTap,
      ),
    );
  }
}

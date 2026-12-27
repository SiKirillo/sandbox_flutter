part of '../../demo.dart';

class HomeScreen extends StatefulWidget {
  static const routePath = '/home';

  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedModule = 0;

  void _openModule(int index, VoidCallback action) {
    setState(() => _selectedModule = index);
    action();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppBloc, AppState>(
      builder: (context, _) {
        final auth = locator<DemoAuthRepository>();
        final name = auth.displayName;
        final greeting = !auth.hasSession
            ? 'demo.home.signed_out'.tr()
            : name == null
            ? 'demo.home.guest_hello'.tr()
            : 'demo.home.hello'.tr(namedArgs: {'name': name});
        final badgeLabel = !auth.hasSession
            ? 'demo.home.badge_out'.tr()
            : name == null
            ? 'demo.home.badge_guest'.tr()
            : 'demo.home.badge_in'.tr();

        return ScaffoldWrapper(
          options: ScaffoldWrapperOptions(
            contentPadding: shellBodyPadding(context),
            safeArea: const [SafeAreaType.top],
            backgroundColor: PaletteColors.scaffold(),
          ),
          child: ListView(
            children: [
              DemoBrandTop(trailing: DemoStatusBadge(label: badgeLabel)),
              SizedBox(height: 16.0),
              CustomText(
                text: 'demo.home.eyebrow'.tr().toUpperCase(),
                style: _homeMicroStyle(),
                isVerticalCentered: false,
              ),
              SizedBox(height: 8.0),
              CustomText(
                text: greeting,
                style: TextTypography.semiBold24().copyWith(
                  fontSize: 23.0,
                  fontWeight: FontWeight.w700,
                  height: 1.22,
                  letterSpacing: -0.345,
                  color: PaletteColors.text(),
                ),
                maxLines: 3,
                isVerticalCentered: false,
              ),
              SizedBox(height: 6.0),
              CustomText(
                text: 'demo.home.subtitle'.tr(),
                style: TextTypography.regular16().copyWith(
                  height: 1.45,
                  color: PaletteColors.textAlternative(),
                ),
                maxLines: 3,
                isVerticalCentered: false,
              ),
              DemoSectionHead(
                title: 'demo.home.modules'.tr(),
                count: '05',
                titleStyle: _homeSectionMicroStyle(),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: DemoModuleCard(
                      title: 'demo.home.camera'.tr(),
                      hint: 'demo.home.camera_hint'.tr(),
                      code: '01',
                      art: DemoModuleArt.camera,
                      selected: _selectedModule == 0,
                      onTap: () => _openModule(
                        0,
                        () => AppNavigation.push(CameraScreen.routePath),
                      ),
                    ),
                  ),
                  SizedBox(width: 10.0),
                  Expanded(
                    child: DemoModuleCard(
                      title: 'demo.home.scanner'.tr(),
                      hint: 'demo.home.scanner_hint'.tr(),
                      code: '02',
                      art: DemoModuleArt.scanner,
                      selected: _selectedModule == 1,
                      onTap: () => _openModule(
                        1,
                        () => AppNavigation.push(ScannerScreen.routePath),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 10.0),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: DemoModuleCard(
                      title: 'demo.home.logger'.tr(),
                      hint: 'demo.home.logger_hint'.tr(),
                      code: '03',
                      art: DemoModuleArt.log,
                      selected: _selectedModule == 2,
                      onTap: () => _openModule(
                        2,
                        () => AppNavigation.push(LoggerScreen.routePath),
                      ),
                    ),
                  ),
                  SizedBox(width: 10.0),
                  Expanded(
                    child: DemoModuleCard(
                      title: 'demo.home.health'.tr(),
                      hint: 'demo.home.health_hint'.tr(),
                      code: '04',
                      art: DemoModuleArt.health,
                      selected: _selectedModule == 3,
                      onTap: () => _openModule(
                        3,
                        () => AppNavigation.push(HealthConnectScreen.routePath),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 10.0),
              DemoModuleCard(
                title: 'demo.home.widgets'.tr(),
                hint: 'demo.home.widgets_hint'.tr(),
                code: '05',
                art: DemoModuleArt.widgets,
                wide: true,
                selected: _selectedModule == 4,
                onTap: () => _openModule(
                  4,
                  () => AppNavigation.go(WidgetGalleryScreen.routePath),
                ),
              ),
              DemoSectionHead(
                title: 'demo.home.recent'.tr(),
                count: '03',
                margin: EdgeInsets.only(top: 18.0, bottom: 8.0),
                titleStyle: _homeSectionMicroStyle(),
              ),
              DemoSurfaceTile(
                title: 'demo.home.recent_camera'.tr(),
                subtitle: 'demo.home.recent_camera_hint'.tr(),
                homeRipple: true,
                onTap: () => AppNavigation.push(CameraScreen.routePath),
              ),
              DemoSurfaceTile(
                title: 'demo.home.recent_scanner'.tr(),
                subtitle: 'demo.home.recent_scanner_hint'.tr(),
                homeRipple: true,
                onTap: () => AppNavigation.push(ScannerScreen.routePath),
              ),
              DemoSurfaceTile(
                title: 'demo.home.recent_log'.tr(),
                subtitle: 'demo.home.recent_log_hint'.tr(),
                homeRipple: true,
                onTap: () => AppNavigation.push(LoggerScreen.routePath),
              ),
            ],
          ),
        );
      },
    );
  }
}

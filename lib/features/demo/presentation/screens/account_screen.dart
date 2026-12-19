part of '../../demo.dart';

/// Account tab. A missing session shows the sign-in form. A guest or a
/// signed-in member shows the profile. Logout lives only here.
class AccountScreen extends StatelessWidget {
  static const routePath = '/account';

  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppBloc, AppState>(
      builder: (context, _) {
        final auth = locator<DemoAuthRepository>();
        if (!auth.hasSession) {
          return const LoginScreen(embedded: true);
        }
        return _AccountProfile(isGuest: auth.isGuest, name: auth.displayName);
      },
    );
  }
}

class _AccountProfile extends StatelessWidget {
  final bool isGuest;
  final String? name;

  const _AccountProfile({required this.isGuest, required this.name});

  String get _initials {
    if (isGuest || name == null || name!.trim().isEmpty) {
      return 'G';
    }
    final parts = name!.trim().split(RegExp(r'\s+'));
    final letters = parts.take(2).map((part) => part[0]).join();
    return letters.toUpperCase();
  }

  String get _title {
    if (isGuest || name == null) {
      return 'demo.account.guest_name'.tr();
    }
    return name!;
  }

  void _notify({required String title, required String message}) {
    locator<InAppNotificationProvider>().addNotification(
      InAppNotificationData.success(title: title, message: message),
    );
  }

  @override
  Widget build(BuildContext context) {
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
          SizedBox(height: 28.0),
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              width: 72.0,
              height: 72.0,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: PaletteColors.navBarItemActive(),
                borderRadius: BorderRadius.circular(24.0),
              ),
              child: CustomText(
                text: _initials,
                style: TextTypography.semiBold24().copyWith(
                  fontSize: 22.0,
                  color: PaletteColors.textWhite(),
                ),
              ),
            ),
          ),
          SizedBox(height: 14.0),
          CustomText(
            text: _title,
            style: TextTypography.semiBold28().copyWith(
              letterSpacing: -0.4,
              color: PaletteColors.text(),
            ),
            maxLines: 2,
            isVerticalCentered: false,
          ),
          SizedBox(height: 6.0),
          CustomText(
            text: isGuest
                ? 'demo.account.guest_subtitle'.tr()
                : 'demo.account.member_subtitle'.tr(),
            style: TextTypography.regular16().copyWith(
              height: 1.45,
              color: PaletteColors.textAlternative(),
            ),
            maxLines: 2,
            isVerticalCentered: false,
          ),
          SizedBox(height: 20.0),
          CustomButton(
            content: 'demo.account.latest'.tr(),
            onTap: () => _notify(
              title: 'demo.account.latest_title'.tr(),
              message: 'demo.account.latest_body'.tr(),
            ),
            options: demoShellButtonOptions,
          ),
          SizedBox(height: 8.0),
          CustomButton(
            content: 'demo.account.edit'.tr(),
            // Mockup "Edit personal data" surfaces an in-app note, not a dialog.
            onTap: () => _notify(
              title: 'demo.account.edit_title'.tr(),
              message: 'demo.account.edit_body'.tr(),
            ),
            type: CustomButtonType.bordered,
            options: demoShellButtonOptions,
          ),
          DemoSectionHead(
            title: 'demo.account.personal'.tr(),
            margin: EdgeInsets.only(top: 22.0, bottom: 8.0),
          ),
          DemoSurfaceTile(title: 'demo.auth.name'.tr(), subtitle: _title),
          DemoSurfaceTile(
            title: 'demo.account.email'.tr(),
            subtitle: 'demo.account.not_set'.tr(),
          ),
          DemoSurfaceTile(
            title: 'demo.account.phone'.tr(),
            subtitle: 'demo.account.not_set'.tr(),
          ),
          DemoSectionHead(
            title: 'demo.account.notifications'.tr(),
            margin: EdgeInsets.only(top: 22.0, bottom: 8.0),
          ),
          DemoSurfaceTile(
            title: 'demo.account.note_sign_in'.tr(),
            subtitle: 'demo.account.note_sign_in_hint'.tr(),
            trailing: const SizedBox.shrink(),
            onTap: () => _notify(
              title: 'demo.account.note_sign_in'.tr(),
              message: 'demo.account.note_sign_in_body'.tr(),
            ),
          ),
          DemoSurfaceTile(
            title: 'demo.account.note_import'.tr(),
            subtitle: 'demo.account.note_import_hint'.tr(),
            trailing: const SizedBox.shrink(),
            onTap: () => _notify(
              title: 'demo.account.note_import'.tr(),
              message: 'demo.account.note_import_body'.tr(),
            ),
          ),
          DemoSurfaceTile(
            title: 'demo.account.note_camera'.tr(),
            subtitle: 'demo.account.note_camera_hint'.tr(),
            trailing: const SizedBox.shrink(),
            onTap: () => _notify(
              title: 'demo.account.note_camera'.tr(),
              message: 'demo.account.note_camera_body'.tr(),
            ),
          ),
          // Mockup `.session-strip`: create + logout under a top rule.
          Container(
            margin: const EdgeInsets.only(top: 32.0),
            padding: const EdgeInsets.only(top: 20.0),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: PaletteColors.text125())),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (isGuest) ...[
                  CustomButton(
                    content: 'demo.login.create_account'.tr(),
                    onTap: () =>
                        AppNavigation.push(RegistrationScreen.routePath),
                    options: demoShellButtonOptions,
                  ),
                  SizedBox(height: 8.0),
                ],
                CustomButton(
                  content: 'button.logout'.tr(),
                  onTap: () => locator<AppRepository>().logout(),
                  options: demoShellButtonOptions.copyWith(
                    variant: CustomButtonVariant.secondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

part of '../../demo.dart';

class WidgetGalleryScreen extends StatefulWidget {
  static const routePath = '/widgets';

  const WidgetGalleryScreen({super.key});

  @override
  State<WidgetGalleryScreen> createState() => _WidgetGalleryScreenState();
}

class _WidgetGalleryScreenState extends State<WidgetGalleryScreen> {
  final _fieldController = TextEditingController(text: 'Sandbox');
  final _passwordController = TextEditingController(text: 'sandboxdemo');
  final _searchController = TextEditingController();
  final _lockedController = TextEditingController();
  final _errorController = TextEditingController();
  final _busyController = TextEditingController(text: 'Health Connect');
  final _validController = TextEditingController(text: 'Alex Rivera');
  final _noteController = TextEditingController(
    text: 'Two lines already, so the field is not a single row.',
  );
  bool _switchValue = true;
  bool _checkValue = false;
  bool _loadingBusy = false;
  String _otpValue = '4';
  bool _otpTouched = false;
  String? _dropdownValue;
  bool _dropdownTouched = false;

  static const _dropdownItems = <String>[
    'demo.home.camera',
    'demo.home.scanner',
    'demo.home.health',
  ];

  @override
  void initState() {
    super.initState();
    _lockedController.text = 'demo.gallery.locked'.tr();
  }

  @override
  void dispose() {
    _fieldController.dispose();
    _passwordController.dispose();
    _searchController.dispose();
    _lockedController.dispose();
    _errorController.dispose();
    _busyController.dispose();
    _validController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _showDialog() {
    locator<InAppDialogsProvider>().showDialogCustom(
      child: const DemoGalleryDialog(),
    );
  }

  void _showToast() {
    locator<InAppToastProvider>().addToast(
      InAppToastData.custom(
        key: ValueKey('app-toast'),
        description: 'demo.gallery.toast_body'.tr(),
      ),
    );
  }

  void _showNotification() {
    locator<InAppNotificationProvider>().addNotification(
      InAppNotificationData.success(
        title: EnvironmentConstants.appName,
        message: 'demo.gallery.notification_body'.tr(),
      ),
    );
  }

  void _showSheet() {
    locator<InAppDialogsProvider>().showBottomSheetCustom(
      child: const DemoGalleryBottomSheet(),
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
              text: 'demo.gallery.eyebrow'.tr().toUpperCase(),
              style: TextTypography.mono(
                letterSpacing: 1.2,
                color: PaletteColors.textGray(),
              ),
            ),
          ),
          SizedBox(height: 10.0),
          CustomText(
            text: 'demo.nav.widgets'.tr(),
            style: TextTypography.bold30().copyWith(
              color: PaletteColors.text(),
            ),
            isVerticalCentered: false,
          ),
          SizedBox(height: 7.0),
          CustomText(
            text: 'demo.gallery.lead'.tr(),
            style: TextTypography.regular16().copyWith(
              height: 1.45,
              color: PaletteColors.textAlternative(),
            ),
            maxLines: 4,
            isVerticalCentered: false,
          ),
          SizedBox(height: 18.0),
          DemoBlockLabel(text: 'demo.gallery.block_theme'.tr()),
          DemoThemeCard(
            onTap: () {
              locator<InAppNotificationProvider>().addNotification(
                InAppNotificationData.success(
                  title: 'demo.gallery.theme_midnight'.tr(),
                  message: 'demo.gallery.theme_stays'.tr(),
                ),
              );
            },
          ),
          SizedBox(height: 18.0),
          DemoBlockLabel(text: 'demo.gallery.block_field'.tr()),
          CustomTextInputField(
            controller: _fieldController,
            labelText: 'demo.gallery.field'.tr(),
            hintText: 'demo.gallery.field_hint'.tr(),
            isRequiredField: true,
            helperText: 'demo.gallery.field_help'.tr(),
            // Mockup demo field shows a muted "Aa" affix until focus.
            prefixIcon: CustomText(
              text: 'Aa',
              style: TextTypography.semiBold12().copyWith(
                color: PaletteColors.textGray(),
              ),
            ),
            options: const CustomInputFieldOptions(
              showPrefixWhileFocused: false,
            ),
          ),
          SizedBox(height: 18.0),
          DemoBlockLabel(text: 'demo.gallery.block_error'.tr()),
          CustomTextInputField(
            controller: _errorController,
            labelText: 'demo.auth.name'.tr(),
            hintText: 'demo.gallery.required_hint'.tr(),
            errorText: 'demo.error.empty_name'.tr(),
          ),
          SizedBox(height: 12.0),
          CustomTextInputField(
            controller: _lockedController,
            labelText: 'demo.gallery.disabled'.tr(),
            isDisabled: true,
          ),
          SizedBox(height: 18.0),
          DemoBlockLabel(text: 'demo.gallery.block_password'.tr()),
          CustomTextInputField(
            controller: _passwordController,
            labelText: 'demo.auth.password'.tr(),
            isProtectedField: true,
          ),
          SizedBox(height: 12.0),
          CustomTextInputField(
            controller: _noteController,
            labelText: 'demo.gallery.note'.tr(),
            hintText: 'demo.gallery.note_hint'.tr(),
            helperText: 'demo.gallery.note_help'.tr(),
            options: CustomInputFieldOptions(maxLines: 3),
          ),
          SizedBox(height: 18.0),
          DemoBlockLabel(text: 'demo.gallery.block_search'.tr()),
          CustomSearchInputField(
            controller: _searchController,
            labelText: 'demo.gallery.search'.tr(),
            hintText: 'demo.gallery.search_hint'.tr(),
            isOptionalField: true,
          ),
          SizedBox(height: 18.0),
          DemoBlockLabel(text: 'demo.gallery.block_status'.tr()),
          CustomTextInputField(
            controller: _busyController,
            labelText: 'demo.gallery.import'.tr(),
            helperText: 'demo.gallery.busy_help'.tr(),
            isProcessing: true,
          ),
          SizedBox(height: 12.0),
          CustomTextInputField(
            controller: _validController,
            labelText: 'demo.auth.name'.tr(),
            helperText: 'demo.gallery.valid_help'.tr(),
            isValidField: true,
          ),
          SizedBox(height: 18.0),
          DemoBlockLabel(text: 'demo.gallery.block_otp'.tr()),
          CustomOtpCodeInputField(
            count: 4,
            initialValue: '4',
            errorText: _otpTouched && _otpValue.length != 4
                ? 'demo.gallery.otp_incomplete'.tr()
                : null,
            onChanged: (value) => setState(() {
              _otpTouched = true;
              _otpValue = value;
            }),
            onFocusChange: (hasFocus) {
              if (!hasFocus) {
                setState(() => _otpTouched = true);
              }
            },
          ),
          SizedBox(height: 18.0),
          DemoBlockLabel(text: 'demo.gallery.block_dropdown'.tr()),
          PressRippleHost(
            borderRadius: BorderRadius.circular(12.0),
            child: CustomDropdownMenu<String>(
              items: _dropdownItems,
              value: _dropdownValue,
              hintText: 'demo.gallery.dropdown'.tr(),
              errorText: _dropdownTouched && _dropdownValue == null
                  ? 'demo.gallery.dropdown'.tr()
                  : null,
              valueFormatter: (key) => key.tr(),
              onChanged: (value) => setState(() {
                _dropdownTouched = true;
                _dropdownValue = value;
              }),
              onClosed: () => setState(() => _dropdownTouched = true),
              options: CustomDropdownOptions(
                height: 48.0,
                itemHeight: 44.0,
                padding: const EdgeInsets.fromLTRB(12.0, 0.0, 12.0, 0.0),
                itemPadding: const EdgeInsets.fromLTRB(10.0, 0.0, 10.0, 0.0),
                borderRadius: const BorderRadius.all(Radius.circular(12.0)),
                dropdownBorderRadius: const BorderRadius.all(
                  Radius.circular(12.0),
                ),
                dropdownPadding: const EdgeInsets.all(6.0),
                splashColor: PaletteColors.transparent(),
                showChevron: false,
              ),
            ),
          ),
          SizedBox(height: 10.0),
          DemoBlockLabel(text: 'demo.gallery.block_switch'.tr()),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomText(
                      text: 'demo.gallery.switch'.tr(),
                      style: TextTypography.semiBold14().copyWith(
                        color: PaletteColors.text(),
                      ),
                      isVerticalCentered: false,
                    ),
                    CustomText(
                      text: _switchValue
                          ? 'demo.gallery.switch_on'.tr()
                          : 'demo.gallery.switch_off'.tr(),
                      style: TextTypography.regular12().copyWith(
                        color: PaletteColors.textGray(),
                      ),
                      isVerticalCentered: false,
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: 52.0,
                height: 48.0,
                child: Center(
                  child: CustomSwitch(
                    value: _switchValue,
                    size: Size(52.0, 30.0),
                    onChanged: (value) => setState(() => _switchValue = value),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 18.0),
          DemoBlockLabel(text: 'demo.gallery.block_checkbox'.tr()),
          Row(
            children: [
              SizedBox(
                width: 48.0,
                height: 48.0,
                child: Center(
                  child: CustomCheckBox(
                    value: _checkValue,
                    onTap: (value) => setState(() => _checkValue = value),
                    options: CustomCheckBoxOptions(
                      size: 24.0,
                      padding: EdgeInsets.zero,
                      borderWidth: 1.0,
                      checkIconSize: 14.0,
                      duration: OtherConstants.motionFast,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 12.0),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomText(
                      text: 'demo.gallery.checkbox'.tr(),
                      style: TextTypography.semiBold14().copyWith(
                        color: PaletteColors.text(),
                      ),
                      isVerticalCentered: false,
                    ),
                    CustomText(
                      text: _checkValue
                          ? 'demo.gallery.switch_on'.tr()
                          : 'demo.gallery.switch_off'.tr(),
                      style: TextTypography.regular12().copyWith(
                        color: PaletteColors.textGray(),
                      ),
                      isVerticalCentered: false,
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 8.0),
          Row(
            children: [
              SizedBox(
                width: 48.0,
                height: 48.0,
                child: Center(
                  child: CustomCheckBox(
                    value: false,
                    isProcessing: true,
                    onTap: (_) {},
                    options: CustomCheckBoxOptions(
                      size: 24.0,
                      padding: EdgeInsets.zero,
                      borderWidth: 1.0,
                      checkIconSize: 14.0,
                      duration: OtherConstants.motionFast,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 12.0),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomText(
                      text: 'demo.gallery.processing'.tr(),
                      style: TextTypography.semiBold14().copyWith(
                        color: PaletteColors.text(),
                      ),
                      isVerticalCentered: false,
                    ),
                    CustomText(
                      text: 'demo.gallery.processing_hint'.tr(),
                      style: TextTypography.regular12().copyWith(
                        color: PaletteColors.textGray(),
                      ),
                      isVerticalCentered: false,
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 18.0),
          DemoBlockLabel(text: 'demo.gallery.block_tile'.tr()),
          DemoSurfaceTile(
            title: 'demo.gallery.tile_title'.tr(),
            subtitle: 'demo.gallery.tile_sub'.tr(),
            onTap: () {},
            homeRipple: true,
          ),
          SizedBox(height: 10.0),
          DemoBlockLabel(text: 'demo.gallery.block_buttons'.tr()),
          // Primary / Secondary / Warning / Bordered / Text are visual samples
          // only — actions live on the toast / notify / dialog / sheet row.
          CustomButton(
            content: 'demo.gallery.primary'.tr(),
            onTap: () {},
            options: demoGalleryButtonOptions,
          ),
          SizedBox(height: 8.0),
          CustomButton(
            content: 'demo.gallery.secondary'.tr(),
            onTap: () {},
            options: demoGalleryButtonOptions.copyWith(
              variant: CustomButtonVariant.secondary,
            ),
          ),
          SizedBox(height: 8.0),
          CustomButton(
            content: 'demo.gallery.warning'.tr(),
            onTap: () {},
            options: demoGalleryButtonOptions.copyWith(
              variant: CustomButtonVariant.warning,
            ),
          ),
          SizedBox(height: 8.0),
          CustomButton(
            content: 'demo.gallery.bordered'.tr(),
            onTap: () {},
            type: CustomButtonType.bordered,
            options: demoGalleryButtonOptions,
          ),
          SizedBox(height: 8.0),
          CustomButton.text(
            content: 'demo.gallery.text_button'.tr(),
            onTap: () {},
            isExpanded: true,
            options: demoGalleryButtonOptions.copyWith(
              contentColor: PaletteColors.accentSoft(),
              backgroundColor: PaletteColors.transparent(),
            ),
          ),
          SizedBox(height: 8.0),
          Row(
            children: [
              CustomButton.icon(
                content: SvgPicture.asset(
                  ImageConstants.plus,
                  width: 22.0,
                  height: 22.0,
                  colorFilter: ColorFilter.mode(
                    PaletteColors.text(),
                    BlendMode.srcIn,
                  ),
                ),
                onTap: () {},
                options: CustomButtonOptions(
                  size: 48.0,
                  padding: EdgeInsets.zero,
                  backgroundColor: PaletteColors.elevatedSurface(),
                  borderRadius: const BorderRadius.all(Radius.circular(12.0)),
                  pressMotion: true,
                ),
              ),
              SizedBox(width: 8.0),
              Expanded(
                child: CustomButton(
                  content: _loadingBusy
                      ? 'demo.gallery.loading_busy'.tr()
                      : 'demo.gallery.loading'.tr(),
                  onTap: () {
                    if (_loadingBusy) return;
                    setState(() => _loadingBusy = true);
                    Future<void>.delayed(
                      const Duration(milliseconds: 1200),
                      () {
                        if (!mounted) return;
                        setState(() => _loadingBusy = false);
                      },
                    );
                  },
                  isDisabled: _loadingBusy,
                  options: demoGalleryButtonOptions,
                ),
              ),
              SizedBox(width: 8.0),
              Expanded(
                child: CustomButton(
                  content: 'demo.gallery.disabled'.tr(),
                  onTap: () {},
                  isDisabled: true,
                  options: demoGalleryButtonOptions.copyWith(
                    variant: CustomButtonVariant.secondary,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 8.0),
          CustomButton(
            content: 'demo.gallery.toast'.tr(),
            onTap: _showToast,
            options: demoGalleryButtonOptions.copyWith(
              variant: CustomButtonVariant.secondary,
            ),
          ),
          SizedBox(height: 8.0),
          CustomButton(
            content: 'demo.gallery.notify'.tr(),
            onTap: _showNotification,
            options: demoGalleryButtonOptions.copyWith(
              variant: CustomButtonVariant.secondary,
            ),
          ),
          SizedBox(height: 8.0),
          CustomButton(
            content: 'demo.gallery.dialog'.tr(),
            onTap: _showDialog,
            options: demoGalleryButtonOptions.copyWith(
              variant: CustomButtonVariant.secondary,
            ),
          ),
          SizedBox(height: 8.0),
          CustomButton(
            content: 'demo.gallery.sheet'.tr(),
            onTap: _showSheet,
            options: demoGalleryButtonOptions.copyWith(
              variant: CustomButtonVariant.secondary,
            ),
          ),
        ],
      ),
    );
  }
}

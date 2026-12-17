part of '../../demo.dart';

class WidgetGalleryScreen extends StatefulWidget {
  static const routePath = '/widgets';

  const WidgetGalleryScreen({super.key});

  @override
  State<WidgetGalleryScreen> createState() => _WidgetGalleryScreenState();
}

class _WidgetGalleryScreenState extends State<WidgetGalleryScreen> {
  final _fieldController = TextEditingController();
  bool _switchValue = true;
  bool _checkValue = false;

  @override
  void dispose() {
    _fieldController.dispose();
    super.dispose();
  }

  void _showDialog() {
    locator<InAppDialogsProvider>().showDialogCustom(
      child: CustomActionDialog(
        title: 'demo.gallery.dialog_title'.tr(),
        content: 'demo.gallery.dialog_body'.tr(),
        cancelText: 'button.close'.tr(),
        actionText: 'button.its_clear'.tr(),
        onCancel: () {},
        onAction: () {},
      ),
    );
  }

  void _showToast() {
    locator<InAppToastProvider>().addToast(
      InAppToastData.custom(
        key: ValueKey('demo-gallery-toast'),
        label: 'demo.gallery.toast_title'.tr(),
        description: 'demo.gallery.toast_body'.tr(),
      ),
    );
  }

  void _showNotification() {
    locator<InAppNotificationProvider>().addNotification(
      InAppNotificationData.success(message: 'demo.gallery.notification'.tr()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ScaffoldWrapper(
      appBar: CustomAppBar(
        content: 'demo.home.widgets'.tr(),
        leading: SizedBox.shrink(),
        onGoBack: () => AppRouter.configs.pop(),
        options: CustomAppBarOptions(withBackButton: true),
      ),
      options: ScaffoldWrapperOptions(
        contentPadding: EdgeInsets.fromLTRB(24.0, 8.0, 24.0, 24.0),
        safeArea: [SafeAreaType.bottom],
      ),
      child: ListView(
        children: [
          CustomText(
            text: 'demo.gallery.lead'.tr(),
            style: TextTypography.regular16().copyWith(
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.72),
            ),
            maxLines: 4,
            isVerticalCentered: false,
          ),
          SizedBox(height: 24.0),
          CustomTextInputField(
            controller: _fieldController,
            labelText: 'demo.gallery.field'.tr(),
            hintText: 'demo.gallery.field_hint'.tr(),
          ),
          SizedBox(height: 16.0),
          Row(
            children: [
              Expanded(
                child: CustomText(
                  text: 'demo.gallery.switch'.tr(),
                  style: TextTypography.medium16().copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                  isVerticalCentered: false,
                ),
              ),
              CustomSwitch(
                value: _switchValue,
                size: Size(52.0, 32.0),
                onChanged: (value) => setState(() => _switchValue = value),
              ),
            ],
          ),
          SizedBox(height: 16.0),
          Row(
            children: [
              CustomCheckBox(
                value: _checkValue,
                onTap: (value) => setState(() => _checkValue = value),
                options: CustomCheckBoxOptions(size: 28.0, checkIconSize: 16.0),
              ),
              SizedBox(width: 12.0),
              Expanded(
                child: CustomText(
                  text: 'demo.gallery.checkbox'.tr(),
                  style: TextTypography.medium16().copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                  maxLines: 2,
                  isVerticalCentered: false,
                ),
              ),
            ],
          ),
          SizedBox(height: 24.0),
          CustomButton(content: 'demo.gallery.dialog'.tr(), onTap: _showDialog),
          SizedBox(height: 8.0),
          CustomButton(
            content: 'demo.gallery.toast'.tr(),
            onTap: _showToast,
            options: CustomButtonOptions(
              variant: CustomButtonVariant.secondary,
            ),
          ),
          SizedBox(height: 8.0),
          CustomButton(
            content: 'demo.gallery.notify'.tr(),
            onTap: _showNotification,
            options: CustomButtonOptions(
              variant: CustomButtonVariant.secondary,
            ),
          ),
        ],
      ),
    );
  }
}

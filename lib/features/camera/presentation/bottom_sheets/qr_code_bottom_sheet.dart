part of '../../camera.dart';

class QrCodeBottomSheet extends StatelessWidget {
  final String? description;
  final bool withCloseButton;

  const QrCodeBottomSheet({
    super.key,
    this.description,
    this.withCloseButton = false,
  });

  void _onGoToScannerHandler() {
    AppRouter.configs.pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return DialogWrapper(
      options: DialogWrapperOptions(
        labelPadding: EdgeInsets.zero,
        contentPadding: EdgeInsets.fromLTRB(24.0, 24.0, 24.0, 32.0),
        withCloseButton: withCloseButton,
      ),
      child: ResponsiveWrapper(
        mobile: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 100.0,
              width: 100.0,
              decoration: BoxDecoration(
                color: PaletteColors.logoGreyLiteBG(),
                borderRadius: BorderRadius.all(Radius.circular(12.0)),
              ),
              child: Center(
                child: SvgPicture.asset(
                  ImageConstants.qrCode,
                  width: 54.0,
                  height: 54.0,
                  colorFilter: ColorFilter.mode(
                    PaletteColors.textBlack(),
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ),
            SizedBox(height: 32.0),
            CustomText(
              text: 'camera.qr_code_bottom_sheet.label'.tr(),
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
              maxLines: 3,
            ),
            SizedBox(height: 8.0),
            CustomText(
              text:
                  description ?? 'camera.qr_code_bottom_sheet.description'.tr(),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: PaletteColors.textBlack().withValues(alpha: 0.5),
              ),
              textAlign: TextAlign.center,
              maxLines: 3,
            ),
            SizedBox(height: 32.0),
            CustomButton(
              content: 'camera.qr_code_bottom_sheet.button'.tr(),
              onTap: _onGoToScannerHandler,
            ),
          ],
        ),
      ),
    );
  }
}

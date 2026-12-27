part of '../../demo.dart';

class DemoGalleryBottomSheet extends StatelessWidget {
  const DemoGalleryBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return DialogWrapper(
      options: const DialogWrapperOptions(
        withCloseButton: true,
        // Mockup `.sheet-panel` padding: 16 24 24. Safe bottom is on the provider.
        contentPadding: EdgeInsets.fromLTRB(24.0, 16.0, 24.0, 24.0),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  // Mockup `h3` margin: 28 36 0, inside the panel padding.
                  padding: const EdgeInsets.fromLTRB(36.0, 28.0, 36.0, 0.0),
                  child: CustomText(
                    text: 'demo.gallery.sheet_title'.tr(),
                    style: TextTypography.semiBold20().copyWith(
                      height: 1.2,
                      color: PaletteColors.text(),
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                  ),
                ),
                const SizedBox(height: 8.0),
                CustomText(
                  text: 'demo.gallery.sheet_body'.tr(),
                  style: TextTypography.medium14().copyWith(
                    height: 1.4,
                    color: PaletteColors.text().withValues(alpha: 0.5),
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 5,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24.0),
          Align(
            alignment: Alignment.centerLeft,
            heightFactor: 1.0,
            child: CustomButton(
              content: 'demo.gallery.sheet_continue'.tr(),
              onTap: () => AppNavigation.pop(),
              isExpanded: false,
              options: demoGalleryButtonOptions.copyWith(
                // Mockup `.btn-primary` label is `--accent-on` `#FFFFFF`.
                contentColor: PaletteColors.accentOn(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

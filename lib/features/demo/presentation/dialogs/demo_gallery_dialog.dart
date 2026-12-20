part of '../../demo.dart';

class DemoGalleryDialog extends StatelessWidget {
  const DemoGalleryDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomActionDialog(
      title: 'demo.gallery.dialog_title'.tr(),
      content: 'demo.gallery.dialog_body'.tr(),
      cancelText: 'button.close'.tr(),
      actionText: 'button.its_clear'.tr(),
      type: CustomActionDialogType.none,
      isHorizontalPosition: true,
      // Mockup `.dialog-text`: fg-2, action is the same color and bolder.
      cancelButtonColor: PaletteColors.text(),
      actionButtonColor: PaletteColors.text(),
      onCancel: () {},
      onAction: () {},
    );
  }
}

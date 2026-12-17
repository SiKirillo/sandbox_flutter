part of '../../camera.dart';

class BarcodeManualBottomSheet extends StatefulWidget {
  const BarcodeManualBottomSheet({super.key});

  @override
  State<BarcodeManualBottomSheet> createState() => _BarcodeManualBottomSheetState();
}

class _BarcodeManualBottomSheetState extends State<BarcodeManualBottomSheet> {
  final _controller = TextEditingController();
  bool _isButtonDisabled = true;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_checkButtonDisability);
  }

  @override
  void dispose() {
    _controller.removeListener(_checkButtonDisability);
    _controller.dispose();
    super.dispose();
  }

  void _checkButtonDisability() {
    setState(() {
      _isButtonDisabled = _controller.text.isEmpty;
    });
  }

  void _onSaveBarcodeHandler() {
    AppRouter.configs.pop(_controller.value.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return DialogWrapper(
      label: 'camera.barcode_manual.label'.tr(),
      options: DialogWrapperOptions(
        labelPadding: EdgeInsets.all(24.0),
        contentPadding: EdgeInsets.fromLTRB(24.0, 8.0, 24.0, 0.0),
        withCloseButton: true,
      ),
      child: Stack(
        children: [
          ScrollableWrapper(
            options: ScrollableWrapperOptions(
              type: ScrollableWrapperType.dialog,
              padding: EdgeInsets.fromLTRB(0.0, 8.0, 0.0, 24.0),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CustomTextInputField(
                  controller: _controller,
                  hintText: 'camera.barcode_manual.hint'.tr(),
                  keyboardType: TextInputType.number,
                  options: CustomInputFieldOptions(
                    allowSpaces: false,
                    maxLength: 300,
                  ),
                ),
                SizedBox(height: 20.0),
                CustomButton(
                  content: 'button.save'.tr(),
                  onTap: _onSaveBarcodeHandler,
                  options: CustomButtonOptions(
                    variant: CustomButtonVariant.primary,
                  ),
                  isDisabled: _isButtonDisabled,
                ),
              ],
            ),
          ),
          Positioned(
            top: 0.0,
            left: 0.0,
            right: 0.0,
            child: CustomScrollOpacityGradient(
              size: 8.0,
              colors: [
                PaletteColors.bottomSheetBG(),
                PaletteColors.bottomSheetBG().withValues(alpha: 0.0),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

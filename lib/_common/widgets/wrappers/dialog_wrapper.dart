part of '../../common.dart';

/// Chrome for a custom dialog body: title, description, close, and a processing lock.
///
/// Use [DialogWrapper] for that chrome. Do not rebuild it from a raw [Dialog].
/// Present it through [InAppDialogsProvider]. [isProcessing] absorbs taps,
/// fades the body, and shows [InAppOverlayPlaceholder]. A close handler that
/// is null unfocuses the keyboard and pops.
class DialogWrapper extends StatelessWidget {
  final Object? label, description;
  final VoidCallback? onClose;
  final DialogWrapperOptions options;
  final bool isProcessing;
  final bool isDisabled;
  final Function(bool, dynamic)? onPopInvoked;
  final Widget child;

  const DialogWrapper({
    super.key,
    this.label,
    this.description,
    this.onClose,
    this.options = const DialogWrapperOptions(),
    this.isProcessing = false,
    this.isDisabled = false,
    this.onPopInvoked,
    required this.child,
  }) : assert(label is String || label is Widget || label == null),
       assert(
         description is String || description is Widget || description == null,
       );

  void _closeButtonHandler(BuildContext context) {
    if (onClose != null) {
      onClose!();
    } else {
      FocusManager.instance.primaryFocus?.unfocus();
      Navigator.of(context).pop();
    }
  }

  Widget? _buildLabelWidget(BuildContext context) {
    if (label == null) return null;

    if (label is String) {
      return CustomText(
        text: label as String,
        style: options.labelStyle ?? Theme.of(context).textTheme.headlineSmall,
        textAlign: TextAlign.center,
        maxLines: 2,
      );
    }

    if (label is Widget) return label as Widget;
    throw ArgumentError.value(
      label,
      'label',
      'Expected String, Widget or null',
    );
  }

  Widget? _buildDescriptionWidget(BuildContext context) {
    if (description == null) return null;

    if (description is String) {
      return CustomText(
        text: description as String,
        style:
            options.descriptionStyle ??
            Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: PaletteColors.textGray()),
        textAlign: TextAlign.center,
        maxLines: 5,
      );
    }

    if (description is Widget) return description as Widget;
    throw ArgumentError.value(
      description,
      'description',
      'Expected String, Widget or null',
    );
  }

  Widget _buildDialogWidget(BuildContext context) {
    final labelWidget = _buildLabelWidget(context);
    final descriptionWidget = _buildDescriptionWidget(context);

    return Stack(
      alignment: Alignment.topCenter,
      children: [
        AbsorbPointer(
          absorbing: isProcessing || isDisabled,
          child: OpacityWrapper(
            isOpaque: isProcessing || isDisabled,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: options.labelAlignment,
              children: [
                if (labelWidget != null || descriptionWidget != null) ...[
                  Container(
                    width: double.maxFinite,
                    padding: EdgeInsets.only(
                      top: options.labelPadding.top,
                      left: options.labelPadding.left,
                      right: options.labelPadding.right,
                    ),
                    child: Column(
                      crossAxisAlignment: options.labelAlignment,
                      children: [
                        if (labelWidget != null)
                          Padding(
                            padding: options.withCloseButton
                                ? EdgeInsets.only(
                                    right: options.closeButtonPadding.right,
                                  )
                                : EdgeInsets.zero,
                            child: labelWidget,
                          ),
                        if (labelWidget != null && descriptionWidget != null)
                          SizedBox(height: options.labelIndent),
                        ?descriptionWidget,
                      ],
                    ),
                  ),
                ],
                SizedBox(height: options.contentPadding.top),
                Flexible(
                  child: Container(
                    width: double.maxFinite,
                    padding: EdgeInsets.only(
                      bottom: options.contentPadding.bottom,
                      left: options.contentPadding.left,
                      right: options.contentPadding.right,
                    ),
                    child: child,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (options.withScrollTab)
          Container(
            height: 3.0,
            width: 32.0,
            margin: EdgeInsets.only(top: 4.0),
            decoration: BoxDecoration(
              color: PaletteColors.bottomSheetScrollTab(),
              borderRadius: BorderRadius.all(Radius.circular(3.0)),
            ),
          ),
        if (options.withCloseButton)
          Positioned(
            top: options.closeButtonPadding.top,
            right: options.closeButtonPadding.right,
            child: Semantics(
              button: true,
              label: 'button.close'.tr(),
              child: PressRippleHost(
                borderRadius: BorderRadius.circular(12.0),
                child: GestureDetector(
                  onTap: () => _closeButtonHandler(context),
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    height: SizeConstants.defaultButtonIconSize,
                    width: SizeConstants.defaultButtonIconSize,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      // Mockup `.sheet-close`: fg-2 at 8% on a 24 circle.
                      color: PaletteColors.text().withValues(alpha: 0.08),
                    ),
                    child: SvgPicture.asset(
                      ImageConstants.close,
                      // Mockup `.sheet-close` glyph sits inside the 24 circle.
                      height: 14.0,
                      width: 14.0,
                      colorFilter: ColorFilter.mode(
                        PaletteColors.text(),
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        if (isProcessing)
          Positioned(
            top: 0.0,
            bottom: 0.0,
            child: Center(
              child: InAppOverlayPlaceholder(text: options.overlayText),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: options.isCanPop,
      onPopInvokedWithResult: onPopInvoked,
      child: Container(
        constraints: BoxConstraints(
          maxHeight:
              MediaQuery.sizeOf(context).height -
              MediaQuery.viewPaddingOf(context).vertical,
          maxWidth: double.maxFinite,
        ),
        padding: EdgeInsets.only(
          bottom: options.withKeyboardResize
              ? MediaQuery.viewInsetsOf(context).bottom
              : 0.0,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [Flexible(child: _buildDialogWidget(context))],
        ),
      ),
    );
  }
}

/// Title, padding, and processing copy for [DialogWrapper].
///
/// [withCloseButton] defaults to false, so there is no close icon until it is
/// set. [overlayText] is the label on the processing card. [isCanPop] false
/// blocks the system back gesture.
final class DialogWrapperOptions {
  final EdgeInsets labelPadding, contentPadding, closeButtonPadding;
  final double labelIndent;
  final CrossAxisAlignment labelAlignment;
  final TextStyle? labelStyle, descriptionStyle;
  final String? overlayText;
  final bool isCanPop;
  final bool withCloseButton;
  final bool withScrollTab;
  final bool withKeyboardResize;

  const DialogWrapperOptions({
    this.labelPadding = const EdgeInsets.fromLTRB(16.0, 32.0, 16.0, 0.0),
    this.contentPadding = const EdgeInsets.fromLTRB(16.0, 12.0, 16.0, 32.0),
    this.closeButtonPadding = const EdgeInsets.all(12.0),
    this.labelIndent = 8.0,
    this.labelAlignment = CrossAxisAlignment.center,
    this.labelStyle,
    this.descriptionStyle,
    this.overlayText,
    this.isCanPop = true,
    this.withCloseButton = false,
    this.withScrollTab = false,
    this.withKeyboardResize = true,
  });
}

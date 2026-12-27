part of '../../common.dart';

/// Confirm or cancel dialog. Replaces [AlertDialog] and [CupertinoAlertDialog].
///
/// Use [CustomActionDialog]. Do not use those dialogs. Present it through
/// [InAppDialogsProvider]. Android and web use the Material layout; iOS uses
/// the Cupertino layout. An icon is shown only for the Material layout when
/// [type] is not [CustomActionDialogType.none].
class CustomActionDialog extends StatefulWidget {
  final Object title, content;
  final String? cancelText, actionText;
  final bool isCanPop;
  final CustomActionDialogType type;
  final BorderRadiusGeometry borderRadius;
  final Color? cancelButtonColor, actionButtonColor;
  final bool isCriticalAction;
  final bool isHorizontalPosition;
  final bool isReversedPosition;
  final Function()? onCancel, onAction;
  final Function(bool, dynamic)? onPopInvoked;

  const CustomActionDialog({
    super.key,
    required this.title,
    required this.content,
    this.cancelText,
    this.actionText,
    this.isCanPop = true,
    this.type = CustomActionDialogType.none,
    this.borderRadius = const BorderRadius.all(Radius.circular(24.0)),
    this.cancelButtonColor,
    this.actionButtonColor,
    this.isCriticalAction = false,
    this.isHorizontalPosition = false,
    this.isReversedPosition = false,
    this.onCancel,
    this.onAction,
    this.onPopInvoked,
  }) : assert(title is Widget || title is String),
       assert(content is Widget || content is String);

  @override
  State<CustomActionDialog> createState() => _CustomActionDialogState();
}

class _CustomActionDialogState extends State<CustomActionDialog> {
  bool _isProcessing = false;
  bool get _isMaterialDesign => kIsWeb || Platform.isAndroid;

  /// Measures text width with the given style.
  double _measureTextWidth(String text, TextStyle style) {
    final textPainter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    );
    textPainter.layout();
    return textPainter.width;
  }

  /// Chooses horizontal vs vertical button layout based on total button text width.
  bool _shouldUseHorizontalLayout() {
    if (!widget.isHorizontalPosition) return false;

    final buttonStyle = TextTypography.semiBold14().copyWith(
      height: 1.0,
      color: _getButtonColor(false),
    );

    double totalTextWidth = 0.0;
    if (widget.cancelText != null) {
      totalTextWidth += _measureTextWidth(widget.cancelText!, buttonStyle);
    }

    if (widget.actionText != null) {
      totalTextWidth += _measureTextWidth(widget.actionText!, buttonStyle);
    }

    final buttonCount =
        (widget.cancelText != null ? 1 : 0) +
        (widget.actionText != null ? 1 : 0);
    totalTextWidth += buttonCount * (8.0 * 2.0);

    if (widget.cancelText != null && widget.actionText != null) {
      totalTextWidth += 16.0;
    }

    return totalTextWidth <= 264.0;
  }

  Future<void> _onCancelHandler() async {
    if (_isProcessing) return;
    if (widget.onCancel != null) {
      _isProcessing = true;
      try {
        await widget.onCancel!();
      } finally {
        if (mounted) _isProcessing = false;
      }
    }

    if (mounted) Navigator.of(context).pop(false);
  }

  Future<void> _onActionHandler() async {
    if (_isProcessing) return;
    if (widget.onAction != null) {
      _isProcessing = true;
      try {
        await widget.onAction!();
      } finally {
        if (mounted) _isProcessing = false;
      }
    }

    if (mounted) Navigator.of(context).pop(true);
  }

  Color _getButtonColor(bool isAction) {
    /// Custom
    if (widget.cancelButtonColor != null && !isAction) {
      return widget.cancelButtonColor!;
    }

    if (widget.actionButtonColor != null && isAction) {
      return widget.actionButtonColor!;
    }

    /// Without color
    if (!isAction) {
      return PaletteColors.dialogCancel();
    }

    /// Critical
    if (widget.isCriticalAction) {
      return PaletteColors.dialogAction();
    }

    /// Default
    switch (widget.type) {
      case CustomActionDialogType.error:
        return PaletteColors.dialogAction();

      case CustomActionDialogType.info:
        return PaletteColors.dialogInfo();

      case CustomActionDialogType.none:
        return PaletteColors.dialogCancel();
    }
  }

  /// Widgets
  Widget _buildTitleWidget({bool includeIcon = true}) {
    late final Widget title;
    if (widget.title is String) {
      if (_isMaterialDesign) {
        title = CustomText(
          text: widget.title as String,
          style:
              (Theme.of(context).dialogTheme.titleTextStyle ??
                      TextTypography.semiBold16())
                  .copyWith(color: PaletteColors.text()),
          maxLines: 3,
        );
      } else {
        title = CustomText(
          text: widget.title as String,
          style: Theme.of(context).dialogTheme.titleTextStyle?.copyWith(
            fontFamily: 'OpenSans',
            fontSize: 16.0,
            fontWeight: FontWeight.w600,
            height: 22.0 / 16.0,
          ),
          textAlign: TextAlign.center,
          maxLines: 3,
        );
      }
    } else if (widget.title is Widget) {
      title = widget.title as Widget;
    } else {
      throw ArgumentError.value(
        widget.title,
        'title',
        'Expected String or Widget',
      );
    }

    final showIcon =
        includeIcon &&
        _isMaterialDesign &&
        widget.type != CustomActionDialogType.none;
    if (!showIcon) return title;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: SvgPicture.asset(
            widget.type == CustomActionDialogType.error
                ? ImageConstants.alertTriangle
                : ImageConstants.info,
            height: 26.0,
            width: 26.0,
          ),
        ),
        SizedBox(height: 12.0),
        title,
      ],
    );
  }

  Widget _buildContentWidget() {
    if (widget.content is String) {
      if (_isMaterialDesign) {
        return CustomText(
          text: widget.content as String,
          // Mockup `.dialog-panel p`: 12 / 500, fg-2 at 70%. Theme styles are
          // not reliable under the material_ui bridge, so color comes from the palette.
          style: TextTypography.medium12().copyWith(
            color: PaletteColors.text().withValues(alpha: 0.7),
          ),
          maxLines: 10,
        );
      }

      return CustomText(
        text: widget.content as String,
        style: TextTypography.medium12().copyWith(
          fontFamily: 'OpenSans',
          fontSize: 13.0,
          fontWeight: FontWeight.w500,
          height: 18.0 / 13.0,
          color: PaletteColors.text().withValues(alpha: 0.7),
        ),
        maxLines: 10,
      );
    }

    if (widget.content is Widget) {
      return widget.content as Widget;
    } else {
      throw ArgumentError.value(
        widget.content,
        'content',
        'Expected String or Widget',
      );
    }
  }

  Widget _buildActionsWidget() {
    final shouldUseHorizontal = _shouldUseHorizontalLayout();

    if (shouldUseHorizontal) {
      final buttons = [
        if (widget.cancelText != null)
          _buildMaterialButton(widget.cancelText!, _onCancelHandler),
        if (widget.cancelText != null && widget.actionText != null)
          SizedBox(width: 4.0),
        if (widget.actionText != null)
          _buildMaterialButton(
            widget.actionText!,
            _onActionHandler,
            isAction: true,
          ),
      ];

      return Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: widget.isReversedPosition
            ? buttons.reversed.toList()
            : buttons,
      );
    }

    final buttons = [
      if (widget.cancelText != null)
        Align(
          alignment: Alignment.centerRight,
          child: _buildMaterialButton(widget.cancelText!, _onCancelHandler),
        ),
      if (widget.cancelText != null && widget.actionText != null)
        SizedBox(height: 16.0),
      if (widget.actionText != null)
        Align(
          alignment: Alignment.centerRight,
          child: _buildMaterialButton(
            widget.actionText!,
            _onActionHandler,
            isAction: true,
          ),
        ),
    ];

    return Column(
      children: widget.isReversedPosition ? buttons.reversed.toList() : buttons,
    );
  }

  Widget _buildMaterialButton(
    String text,
    VoidCallback onTap, {
    bool isAction = false,
  }) {
    // Mockup `.dialog-text` / `.dialog-text-action`: 14 / 600, action 700.
    return CustomButton.text(
      content: text,
      onTap: onTap,
      options: CustomButtonOptions(
        height: 38.0,
        padding: EdgeInsets.symmetric(horizontal: 8.0),
        contentColor: _getButtonColor(isAction),
        textStyle: TextTypography.semiBold14().copyWith(
          height: 1.0,
          fontWeight: isAction ? FontWeight.w700 : FontWeight.w600,
          color: _getButtonColor(isAction),
        ),
        pressMotion: true,
      ),
    );
  }

  Widget _buildCupertinoButton(
    String text,
    VoidCallback onTap, {
    bool isAction = false,
  }) {
    return TextButton(
      onPressed: onTap,
      style: ButtonStyle(
        overlayColor: WidgetStateColor.resolveWith(
          (states) => PaletteColors.transparent(),
        ),
      ),
      child: CustomText(
        text: text,
        style: Theme.of(context).dialogTheme.titleTextStyle?.copyWith(
          color: _getButtonColor(isAction),
          fontFamily: 'OpenSans',
          fontSize: 16.0,
          fontWeight: FontWeight.w400,
          height: 22.0 / 16.0,
        ),
      ),
    );
  }

  /// Dialogs
  Widget _buildMaterialDialog(BuildContext context) {
    final withActions = widget.cancelText != null || widget.actionText != null;
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: widget.borderRadius),
      backgroundColor: PaletteColors.dialog(),
      surfaceTintColor: PaletteColors.transparent(),
      child: Container(
        constraints: BoxConstraints(maxWidth: 280.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 24.0),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.0),
              child: _buildTitleWidget(),
            ),
            SizedBox(height: 12.0),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.0),
              child: _buildContentWidget(),
            ),
            if (withActions) ...[
              SizedBox(height: 16.0),
              Padding(
                padding: EdgeInsets.fromLTRB(8.0, 0.0, 8.0, 8.0),
                child: _buildActionsWidget(),
              ),
            ] else ...[
              SizedBox(height: 14.0),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCupertinoDialog(BuildContext context) {
    final buttons = [
      if (widget.cancelText != null)
        _buildCupertinoButton(widget.cancelText!, _onCancelHandler),
      if (widget.actionText != null)
        _buildCupertinoButton(
          widget.actionText!,
          _onActionHandler,
          isAction: true,
        ),
    ];

    return cupertino.CupertinoTheme(
      data: cupertino.CupertinoThemeData(
        brightness: Theme.of(context).brightness,
      ),
      child: cupertino.CupertinoAlertDialog(
        title: _buildTitleWidget(includeIcon: false),
        content: _buildContentWidget(),
        actions: widget.isReversedPosition
            ? buttons.reversed.toList()
            : buttons,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: widget.isCanPop,
      onPopInvokedWithResult: widget.onPopInvoked,
      child: _isMaterialDesign
          ? _buildMaterialDialog(context)
          : _buildCupertinoDialog(context),
    );
  }
}

/// Icon role for [CustomActionDialog].
///
/// `none` draws no icon. `error` and `info` pick the icon and only affect
/// the Material layout.
enum CustomActionDialogType { error, info, none }

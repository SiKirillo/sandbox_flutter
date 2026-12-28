part of 'in_app_toast_provider.dart';

/// Toast host mounted once in the root stack.
///
/// The root app passes a [ValueKey] because this widget requires one. A
/// replacement plays the hide animation before the next toast is shown.
/// Do not mount a second builder in a screen.
class InAppToastBuilder extends StatefulWidget {
  const InAppToastBuilder({
    required super.key,
  });

  @override
  State<InAppToastBuilder> createState() => _InAppToastBuilderState();
}

class _InAppToastBuilderState extends State<InAppToastBuilder> {
  final _delayDuration = Duration(milliseconds: 50);

  final _provider = locator<InAppToastProvider>();
  InAppToastData? _inAppToast;
  bool _isShowing = false;

  @override
  void initState() {
    super.initState();
    _provider.addListener(_onProviderListener);
  }

  @override
  void dispose() {
    _provider.removeListener(_onProviderListener);
    super.dispose();
  }

  Future<void> _onProviderListener() async {
    final nextToast = _provider.toast;
    if (widget.key != null && widget.key != nextToast?.key && nextToast != null) {
      return;
    }

    if (_inAppToast?.isEqual(nextToast) == true) {
      return;
    }

    if (nextToast == null && _inAppToast == null) {
      return;
    }

    if (nextToast == null && _inAppToast != null) {
      await _onRemoveToastHandler(_inAppToast!);
      return;
    }

    if (nextToast != null) {
      if (_inAppToast == null) {
        await _onShowToastHandler(nextToast);
      } else {
        await _onReplaceToastHandler(nextToast);
      }
    }
  }

  Future<void> _onShowToastHandler(InAppToastData toast) async {
    if (_inAppToast != null) {
      return;
    }

    if (mounted) {
      setState(() {
        _inAppToast = toast;
        _isShowing = true;
      });
    }
  }

  Future<void> _onRemoveToastHandler(InAppToastData toast) async {
    if (_inAppToast?.isEqual(toast) != true) {
      return;
    }

    await _onHideToastHandler();
    if (mounted) {
      setState(() {
        _inAppToast = null;
      });
    }

    await Future.delayed(_delayDuration);
    _provider.removeToast(toast);
  }

  Future<void> _onReplaceToastHandler(InAppToastData toast) async {
    await _onHideToastHandler();
    if (mounted) {
      setState(() {
        _inAppToast = null;
      });
    }

    await Future.delayed(_delayDuration);
    _onShowToastHandler(toast);
  }

  Future<void> _onHideToastHandler() async {
    if (mounted) {
      setState(() {
        _isShowing = false;
      });
    }

    await Future.delayed(OtherConstants.defaultAnimationDuration);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _inAppToast != null
          ? () => _onRemoveToastHandler(_inAppToast!)
          : null,
      child: _InAppToastWidget(
        toast: _inAppToast,
        isShowing: _isShowing,
      ),
    );
  }
}

class _InAppToastWidget extends StatefulWidget {
  final InAppToastData? toast;
  final bool isShowing;

  const _InAppToastWidget({
    required this.toast,
    required this.isShowing,
  });

  @override
  State<_InAppToastWidget> createState() => _InAppToastWidgetState();
}

class _InAppToastWidgetState extends State<_InAppToastWidget> with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;
  InAppToastData? _toast;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: OtherConstants.defaultAnimationDuration,
    );
    _toast = widget.toast;
  }

  @override
  void didUpdateWidget(covariant _InAppToastWidget oldWidget) {
    if (widget.isShowing) {
      _animationController.forward();
      _toast = widget.toast;
    } else {
      _animationController.reverse();
    }

    super.didUpdateWidget(oldWidget);
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Widget _buildLabelWidget(BuildContext context) {
    if (_toast?.label is String) {
      return CustomText(
        text: _toast!.label as String,
        style: TextTypography.medium12().copyWith(
          fontWeight: FontWeight.w500,
          height: 1.4,
          color: PaletteColors.inAppToastText(),
        ),
        maxLines: 3,
        isVerticalCentered: false,
      );
    }

    if (_toast?.label is Widget) return _toast?.label as Widget;
    return SizedBox();
  }

  Widget _buildDescriptionWidget(BuildContext context) {
    if (_toast?.description is String) {
      return CustomText(
        text: _toast!.description as String,
        style: TextTypography.medium12().copyWith(
          height: 1.4,
          color: PaletteColors.textSoft(),
        ),
        maxLines: 3,
        isVerticalCentered: false,
      );
    }

    if (_toast?.description is Widget) return _toast?.description as Widget;
    throw ArgumentError.value(
      _toast?.description,
      'description',
      'Expected String or Widget',
    );
  }

  Widget _buildToastWidget(BuildContext context) {
    if (_toast?.description == null) {
      return SizedBox();
    }

    /// Mockup toast is plain text; keep optional title/action without the old
    /// warning-icon chrome.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_toast?.label != null) ...[
          _buildLabelWidget(context),
          if (_toast?.description != null) SizedBox(height: 2.0),
        ],
        if (_toast?.description != null) _buildDescriptionWidget(context),
        if (_toast?.actionText != null) ...[
          SizedBox(height: 12.0),
          CustomButton(
            content: _toast!.actionText!,
            onTap: () {
              if (_toast?.onAction != null) {
                _toast!.onAction!();
              }
            },
            isExpanded: false,
            options: const CustomButtonOptions(
              height: 32.0,
              padding: EdgeInsets.fromLTRB(12.0, 0.0, 12.0, 0.0),
              borderRadius: BorderRadius.all(Radius.circular(8.0)),
              variant: CustomButtonVariant.secondary,
            ),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (_, child) {
        return Container(
          margin: EdgeInsets.only(
            top: _animationController.value * 16.0,
          ),
          child: Opacity(
            opacity: _animationController.value,
            child: Align(
              heightFactor: _animationController.value,
              child: Transform.scale(
                scaleY: _animationController.value,
                child: Container(
                  // Mockup `.toast`: inset 14, radius 6, border-soft, 12/500.
                  width: double.infinity,
                  margin: const EdgeInsets.symmetric(horizontal: 14.0),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13.0,
                    vertical: 11.0,
                  ),
                  decoration: BoxDecoration(
                    color: PaletteColors.inAppToastBG(),
                    borderRadius: const BorderRadius.all(Radius.circular(6.0)),
                    border: Border.all(
                      color: PaletteColors.buttonBorderAlternative(),
                    ),
                  ),
                  child: _buildToastWidget(context),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

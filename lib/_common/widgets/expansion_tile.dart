part of '../common.dart';

/// Project expansion tile. Replaces [ExpansionTile].
///
/// Use [CustomExpansionTile]. Do not use [ExpansionTile]. A string label or
/// body is drawn with [CustomText]. The open flag is restored from [PageStorage]
/// when a bucket exists. A later [isExpanded] that differs from the internal
/// flag toggles the tile; it does not assign the incoming value.
class CustomExpansionTile extends StatefulWidget {
  final Object label, content;
  final CustomExpansionTileOptions options;
  final bool isExpanded;
  final bool isDisabled;
  final ValueChanged<bool>? onTap;

  const CustomExpansionTile({
    super.key,
    required this.label,
    required this.content,
    this.options = const CustomExpansionTileOptions(),
    this.isExpanded = false,
    this.isDisabled = false,
    this.onTap,
  })  : assert(label is Widget || label is String),
        assert(content is Widget || content is String);

  @override
  State<CustomExpansionTile> createState() => _CustomExpansionTileState();
}

class _CustomExpansionTileState extends State<CustomExpansionTile> with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;
  late final CurvedAnimation _heightFactor;
  bool _isExpanded = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: widget.options.animationDuration,
      vsync: this,
    );

    _heightFactor = CurvedAnimation(
      parent: _animationController.drive(Tween<double>(begin: 0.0, end: 1.0)),
      curve: Curves.easeIn,
    );

    final state = PageStorage.maybeOf(context)?.readState(context);
    _isExpanded = state is bool ? state : widget.isExpanded;
    if (_isExpanded) {
      _animationController.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(covariant CustomExpansionTile oldWidget) {
    if (widget.isExpanded != _isExpanded) {
      _onToggleExpansionHandler(withCallback: false);
    }

    super.didUpdateWidget(oldWidget);
  }

  @override
  void dispose() {
    _animationController.dispose();
    _heightFactor.dispose();
    super.dispose();
  }

  void _onToggleExpansionHandler({bool withCallback = true}) {
    _isExpanded = !_isExpanded;
    if (_isExpanded) {
      _animationController.forward();
    } else {
      _animationController.reverse().then((_) {
        if (!mounted) {
          return;
        }
        setState(() {});
      });
    }

    setState(() {});
    PageStorage.maybeOf(context)?.writeState(context, _isExpanded);

    if (withCallback) {
      widget.onTap?.call(_isExpanded);
    }
  }

  Widget _buildLabelWidget() {
    if (widget.label is String) {
      final theme = Theme.of(context).textTheme;
      final textStyle = widget.options.buttonTextStyle ?? theme.displayMedium ?? theme.bodyLarge ?? const TextStyle();

      return CustomText(
        text: widget.label as String,
        style: textStyle,
        maxLines: 100,
        isVerticalCentered: false,
      );
    }

    if (widget.label is Widget) return widget.label as Widget;
    throw ArgumentError.value(
      widget.label,
      'label',
      'Expected String or Widget',
    );
  }

  Widget _buildContentWidget() {
    if (widget.content is String) {
      final theme = Theme.of(context).textTheme;
      final textStyle = widget.options.contentTextStyle ?? theme.displayMedium ?? theme.bodyLarge ?? const TextStyle();

      return CustomText(
        text: widget.content as String,
        style: textStyle,
        maxLines: 100,
        isVerticalCentered: false,
      );
    }

    if (widget.content is Widget) return widget.content as Widget;
    throw ArgumentError.value(
      widget.content,
      'content',
      'Expected String or Widget',
    );
  }

  Widget _buildExpansionButton(BuildContext context, Widget? child) {
    return Stack(
      children: [
        Positioned.fill(
          top: widget.options.contentBorderRadius,
          child: Container(
            decoration: BoxDecoration(
              color: widget.options.contentColor ?? PaletteColors.cardBG(),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(widget.options.contentBorderRadius),
                bottomRight: Radius.circular(widget.options.contentBorderRadius),
              ),
            ),
          ),
        ),
        ScrollableWrapper(
          options: ScrollableWrapperOptions(
            type: ScrollableWrapperType.dialog,
            padding: EdgeInsets.zero,
            isScrollEnabled: false,
          ),
          child: Column(
            children: [
              CustomButton(
                content: _buildLabelWidget(),
                onTap: _onToggleExpansionHandler,
                options: CustomButtonOptions(
                  height: null,
                  constraints: BoxConstraints(
                    minHeight: SizeConstants.defaultButtonHeight,
                  ),
                  padding: widget.options.buttonPadding,
                  backgroundColor: widget.options.buttonColor,
                ),
                isDisabled: widget.isDisabled,
              ),
              ClipRRect(
                child: Align(
                  heightFactor: _heightFactor.value,
                  child: child,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHiddenDescription(bool isClosed) {
    return Offstage(
      offstage: isClosed,
      child: TickerMode(
        enabled: !isClosed,
        child: Padding(
          padding: widget.options.contentPadding,
          child: Row(
            children: [
              Flexible(
                child: _buildContentWidget(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isClosed = !_isExpanded && _animationController.isDismissed;
    final isShouldRemove = isClosed && !widget.options.withMaintainState;
    final hiddenWidget = _buildHiddenDescription(isClosed);

    return AnimatedBuilder(
      animation: _animationController.view,
      builder: _buildExpansionButton,
      child: isShouldRemove ? null : hiddenWidget,
    );
  }
}

/// Motion and padding for [CustomExpansionTile].
///
/// [withMaintainState] false removes the body from the tree while closed, so
/// state inside it is disposed. The animation is 200 ms, not the 300 ms app default.
class CustomExpansionTileOptions {
  final bool withMaintainState;
  final Duration animationDuration;
  final double contentBorderRadius;
  final EdgeInsets buttonPadding;
  final EdgeInsets contentPadding;
  final Color? buttonColor;
  final Color? contentColor;
  final TextStyle? buttonTextStyle;
  final TextStyle? contentTextStyle;

  const CustomExpansionTileOptions({
    this.withMaintainState = false,
    this.animationDuration = const Duration(milliseconds: 200),
    this.contentBorderRadius = 12.0,
    this.buttonPadding = const EdgeInsets.fromLTRB(20.0, 8.0, 20.0, 8.0),
    this.contentPadding = const EdgeInsets.fromLTRB(12.0, 8.0, 12.0, 8.0),
    this.buttonColor,
    this.contentColor,
    this.buttonTextStyle,
    this.contentTextStyle,
  });
}
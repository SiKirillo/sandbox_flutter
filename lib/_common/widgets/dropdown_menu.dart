part of '../common.dart';

/// Project dropdown. Replaces [DropdownButton] and [DropdownMenu].
///
/// Use [CustomDropdownMenu]. Do not use those Material dropdowns. The menu
/// keeps its own selection and copies [value] in when the parent changes.
/// [isDisabled] blocks opening. [valueFormatter] turns a non-string item into
/// the closed-field label.
///
/// Opens with [showMenu] so it works inside [LookupBoundary] trees where
/// DropdownButton2 cannot find a Material ancestor.
class CustomDropdownMenu<T> extends StatefulWidget {
  final List<T> items;
  final T? value;
  final String? hintText, errorText;
  final CustomDropdownOptions options;
  final bool isExpanded;
  final bool isDisabled;
  final ValueChanged<T?>? onChanged;
  final VoidCallback? onClosed;
  final String Function(T)? valueFormatter;

  const CustomDropdownMenu({
    super.key,
    required this.items,
    this.value,
    this.hintText,
    this.errorText,
    this.options = const CustomDropdownOptions(),
    this.isExpanded = true,
    this.isDisabled = false,
    this.onChanged,
    this.onClosed,
    this.valueFormatter,
  });

  @override
  State<CustomDropdownMenu<T>> createState() => _CustomDropdownMenuState<T>();
}

class _CustomDropdownMenuState<T> extends State<CustomDropdownMenu<T>> {
  bool _isExpanded = false;
  late T? _selectedValue;
  final _buttonKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _selectedValue = widget.value;
  }

  @override
  void didUpdateWidget(covariant CustomDropdownMenu<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != _selectedValue) {
      _selectedValue = widget.value;
    }
  }

  void _onChangedHandler(T? value) {
    setState(() {
      _selectedValue = value;
      _isExpanded = false;
    });
    widget.onChanged?.call(value);
  }

  String _valueToStringFormatter(T? value) {
    if (widget.valueFormatter != null && value != null) {
      return widget.valueFormatter!(value);
    }
    return value.toString();
  }

  String _itemToDisplayString(T item) {
    if (widget.valueFormatter != null) {
      return widget.valueFormatter!(item);
    }
    return item.toString();
  }

  Color _getBorderColor() {
    if (widget.isDisabled) {
      return PaletteColors.dropdownBorder();
    }
    if (widget.errorText != null) {
      return PaletteColors.dropdownBorderError();
    }
    if (_isExpanded) {
      return PaletteColors.dropdownBorderFocused();
    }
    return PaletteColors.dropdownBorder();
  }

  Color _getIconColor() {
    if (widget.isDisabled) {
      return PaletteColors.dropdownIconDisable();
    }
    return PaletteColors.dropdownIconActive();
  }

  TextStyle _getTextStyle() {
    final textStyle = TextTypography.regular16().copyWith(
      color: PaletteColors.dropdownText(),
      decorationThickness: 0.0,
    );

    if (widget.isDisabled) {
      return textStyle.copyWith(color: PaletteColors.dropdownTextDisable());
    }

    if (_selectedValue == null) {
      return textStyle.copyWith(color: PaletteColors.dropdownTextHint());
    }

    return textStyle;
  }

  BoxDecoration _getButtonDecoration() {
    return widget.options.decoration ??
        BoxDecoration(
          color: PaletteColors.dropdownBG(),
          border: Border.all(width: 1.0, color: _getBorderColor()),
          borderRadius: widget.options.borderRadius,
        );
  }

  Future<void> _openMenu() async {
    if (widget.isDisabled || widget.items.isEmpty) {
      return;
    }

    final box = _buttonKey.currentContext?.findRenderObject() as RenderBox?;
    final overlay =
        Overlay.of(context).context.findRenderObject() as RenderBox?;
    if (box == null || overlay == null) {
      return;
    }

    final buttonOffset = box.localToGlobal(Offset.zero, ancestor: overlay);
    final buttonSize = box.size;
    final position = RelativeRect.fromLTRB(
      buttonOffset.dx,
      buttonOffset.dy + buttonSize.height + 6.0,
      overlay.size.width - buttonOffset.dx - buttonSize.width,
      overlay.size.height - buttonOffset.dy - buttonSize.height - 6.0,
    );

    setState(() => _isExpanded = true);

    final selected = await showMenu<T>(
      context: context,
      position: position,
      color: PaletteColors.dropdownItemBG(),
      elevation: 8.0,
      shape: RoundedRectangleBorder(
        borderRadius: widget.options.dropdownBorderRadius,
        side: BorderSide(color: PaletteColors.dropdownBorder()),
      ),
      constraints: BoxConstraints(
        minWidth: buttonSize.width,
        maxWidth: buttonSize.width,
      ),
      items: widget.items.map((item) {
        final isSelected = item == _selectedValue;
        return PopupMenuItem<T>(
          value: item,
          height: widget.options.itemHeight,
          padding: widget.options.itemPadding,
          child: CustomText(
            text: _itemToDisplayString(item),
            style: TextTypography.regular16().copyWith(
              color: isSelected
                  ? PaletteColors.accentSoft()
                  : PaletteColors.dropdownText(),
            ),
          ),
        );
      }).toList(),
    );

    if (!mounted) {
      return;
    }

    setState(() => _isExpanded = false);
    if (selected != null) {
      _onChangedHandler(selected);
    }
    widget.onClosed?.call();
  }

  Widget _buildErrorWidget() {
    return CustomText(
      text: widget.errorText!,
      style: TextTypography.regular12().copyWith(
        height: 1.35,
        color: PaletteColors.textFieldError(),
      ),
      maxLines: 2,
      isVerticalCentered: false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final buttonDecoration = _getButtonDecoration();

    return AbsorbPointer(
      absorbing: widget.isDisabled,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Material(
            type: MaterialType.transparency,
            child: InkWell(
              key: _buttonKey,
              onTap: _openMenu,
              splashFactory:
                  widget.options.splashColor == PaletteColors.transparent()
                  ? NoSplash.splashFactory
                  : null,
              splashColor: widget.options.splashColor,
              highlightColor:
                  widget.options.splashColor == PaletteColors.transparent()
                  ? PaletteColors.transparent()
                  : null,
              borderRadius: widget.options.borderRadius is BorderRadius
                  ? widget.options.borderRadius as BorderRadius
                  : BorderRadius.circular(12.0),
              child: Ink(
                decoration: buttonDecoration,
                child: Container(
                  height: widget.options.height,
                  width: widget.isExpanded
                      ? double.maxFinite
                      : widget.options.width,
                  padding: widget.options.padding,
                  alignment: Alignment.centerLeft,
                  child: Row(
                    children: [
                      Expanded(
                        child: CustomText(
                          text: _selectedValue != null
                              ? _valueToStringFormatter(_selectedValue)
                              : (widget.hintText ?? ''),
                          style: _getTextStyle(),
                          isVerticalCentered: false,
                        ),
                      ),
                      if (widget.options.showChevron) ...[
                        SizedBox(width: 8.0),
                        SvgPicture.asset(
                          ImageConstants.chevronDown,
                          height: 16.0,
                          width: 16.0,
                          colorFilter: ColorFilter.mode(
                            _getIconColor(),
                            BlendMode.srcIn,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (widget.errorText != null && !widget.isDisabled) ...[
            SizedBox(height: 6.0),
            _buildErrorWidget(),
          ],
        ],
      ),
    );
  }
}

/// Closed-field and menu metrics for [CustomDropdownMenu].
///
/// [height] is the closed field (56 by default, the button height). [itemHeight]
/// is each row. [decoration] styles the field; [dropdownDecoration] styles the
/// opened menu.
class CustomDropdownOptions {
  final double height;
  final double itemHeight;
  final double? width;
  final EdgeInsets padding;
  final EdgeInsets dropdownPadding;
  final EdgeInsets itemPadding;
  final BorderRadiusGeometry borderRadius;
  final BorderRadiusGeometry dropdownBorderRadius;
  final BoxDecoration? decoration;
  final BoxDecoration? dropdownDecoration;
  final Color? splashColor;
  final bool showChevron;

  const CustomDropdownOptions({
    this.height = 56.0,
    this.itemHeight = 44.0,
    this.width,
    this.padding = const EdgeInsets.fromLTRB(16.0, 12.0, 16.0, 12.0),
    this.dropdownPadding = const EdgeInsets.fromLTRB(0.0, 6.0, 0.0, 6.0),
    this.itemPadding = const EdgeInsets.fromLTRB(10.0, 0.0, 10.0, 0.0),
    this.borderRadius = const BorderRadius.all(Radius.circular(12.0)),
    this.dropdownBorderRadius = const BorderRadius.all(Radius.circular(12.0)),
    this.decoration,
    this.dropdownDecoration,
    this.splashColor,
    this.showChevron = true,
  });
}

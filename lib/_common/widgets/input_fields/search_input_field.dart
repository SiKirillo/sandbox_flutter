part of '../../common.dart';

/// Search field on the same chrome as [CustomTextInputField].
///
/// Use [CustomSearchInputField] for search. Do not restyle a text field into
/// a search box, and do not use [TextField]. The input action defaults to
/// search. [isOptionalField] changes the label treatment; it does not skip
/// the length limit.
class CustomSearchInputField extends StatefulWidget {
  final TextEditingController controller;
  final FocusNode? focusNode;
  final String? labelText, hintText;
  final Widget? prefixIcon, suffixIcon;
  final bool isDisabled, isAutofocused, isProcessing;
  final bool isOptionalField;
  final TextInputType keyboardType;
  final TextInputAction inputAction;
  final Iterable<String>? autofillHints;
  final List<TextInputFormatter>? formatters;
  final CustomInputFieldOptions options;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onEditingComplete;
  final VoidCallback? onTap;
  final ValueChanged<String>? onFieldSubmitted;
  final ValueChanged<bool>? onFocusChange;
  final VoidCallback? onClear;

  const CustomSearchInputField({
    super.key,
    required this.controller,
    this.focusNode,
    this.labelText,
    this.hintText,
    this.prefixIcon,
    this.suffixIcon,
    this.isDisabled = false,
    this.isAutofocused = false,
    this.isProcessing = false,
    this.isOptionalField = false,
    this.keyboardType = TextInputType.text,
    this.inputAction = TextInputAction.search,
    this.autofillHints,
    this.formatters,
    this.options = const CustomInputFieldOptions(),
    this.onChanged,
    this.onEditingComplete,
    this.onTap,
    this.onFieldSubmitted,
    this.onFocusChange,
    this.onClear,
  });

  @override
  State<CustomSearchInputField> createState() => _CustomSearchInputFieldState();
}

class _CustomSearchInputFieldState extends State<CustomSearchInputField> {
  late final FocusNode _focusNode;

  bool _isFocused = false;
  bool _isFieldEmpty = true;

  @override
  void initState() {
    super.initState();
    _focusNode = widget.focusNode ?? FocusNode();
    _hintTextHandler();
    widget.controller.addListener(_hintTextHandler);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_hintTextHandler);
    if (widget.focusNode == null) {
      _focusNode.dispose();
    }
    super.dispose();
  }

  void _hintTextHandler() {
    final isEmpty = widget.controller.value.text.isEmpty;
    if (_isFieldEmpty != isEmpty) {
      setState(() {
        _isFieldEmpty = isEmpty;
      });
    }
  }

  void _onChangedHandler(String value) {
    if (widget.onChanged != null) {
      widget.onChanged!(value);
    }
  }

  void _onClearFieldHandler() {
    widget.controller.clear();
    if (widget.onClear != null) {
      widget.onClear!();
    }
  }

  void _onFocusChangeHandler(bool value) {
    setState(() {
      _isFocused = value;
    });

    if (widget.onFocusChange != null) {
      widget.onFocusChange!(value);
    }
  }

  TextStyle _getTextStyle() {
    final textStyle = TextTypography.medium12().copyWith(
      color: PaletteColors.textFieldText(),
      decorationThickness: 0.0,
    );

    /// On disabled
    if (widget.isDisabled) {
      return textStyle.copyWith(color: PaletteColors.textFieldTextHint());
    }

    return textStyle;
  }

  TextStyle _getLabelTextStyle() {
    final textStyle = TextTypography.semiBold12().copyWith(
      color: PaletteColors.text(),
      letterSpacing: 0.01 * 12.0,
      decorationThickness: 0.0,
    );

    if (widget.isDisabled) {
      return textStyle.copyWith(color: PaletteColors.textFieldTextHint());
    }

    return textStyle;
  }

  TextStyle _getHintTextStyle() {
    return TextTypography.medium12().copyWith(
      color: PaletteColors.textGray(),
      decorationThickness: 0.0,
    );
  }

  Color _getIconColor({bool isProcessing = false}) {
    /// On disabled
    if (widget.isDisabled) {
      return PaletteColors.textFieldTextHint();
    }

    /// Mockup `.spin` uses the accent stroke on the processing field.
    if (isProcessing && widget.isProcessing) {
      return PaletteColors.textFieldFocused();
    }

    /// On focused & default
    return PaletteColors.textFieldTextHint();
  }

  InputBorder _getBorderStyle() {
    return OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(12.0)),
      borderSide: BorderSide(
        width: 1.0,
        color: _isFocused
            ? PaletteColors.textFieldFocused()
            : PaletteColors.buttonBorderAlternative(),
      ),
    );
  }

  Widget? _buildExternalLabelWidget() {
    if (widget.labelText == null) return null;
    return Padding(
      padding: const EdgeInsets.only(bottom: 5.0),
      child: CustomRichText(
        span: TextSpan(
          text: widget.labelText,
          style: _getLabelTextStyle(),
          children: [
            if (widget.isOptionalField)
              TextSpan(
                text: ' ${'demo.gallery.optional'.tr()}',
                style: TextTypography.regular12().copyWith(
                  height: 1.0,
                  color: PaletteColors.textGray(),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget? _buildPrefixIconWidget() {
    return Padding(
      padding: const EdgeInsets.only(
        left: 12.0,
        right: 2.0,
      ),
      child: SizedBox(
        height: 48.0,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SvgPicture.asset(
              ImageConstants.searchAffix,
              width: 8.0,
              height: 8.0,
              colorFilter: ColorFilter.mode(
                widget.isDisabled
                    ? PaletteColors.textFieldTextHint()
                    : PaletteColors.textGray(),
                BlendMode.srcIn,
              ),
            ),
            if (widget.prefixIcon != null) ...[
              SizedBox(width: 4.0),
              widget.prefixIcon!,
            ],
          ],
        ),
      ),
    );
  }

  Widget? _buildSuffixIconWidget() {
    final showClear =
        widget.options.withClearButton && !_isFieldEmpty && _isFocused;
    if (!showClear && !widget.isProcessing && widget.suffixIcon == null) {
      return null;
    }

    final textStyle = _getTextStyle();
    final suffixIconBottomPadding =
        (textStyle.fontSize ?? 0.0) * (textStyle.height ?? 0.0);

    return Padding(
      padding: EdgeInsets.only(
        left: widget.options.suffixPadding.left,
        right: widget.options.suffixPadding.right,
        bottom: (widget.options.maxLines - 1) * suffixIconBottomPadding,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          if (widget.options.withClearButton && !_isFieldEmpty && _isFocused)
            CustomButton.icon(
              content: SvgPicture.asset(
                ImageConstants.closeCircle,
                height: 16.0,
                width: 16.0,
              ),
              onTap: _onClearFieldHandler,
              options: CustomButtonOptions(
                size: 20.0,
                padding: EdgeInsets.all(2.0),
              ),
            ),
          if (widget.isProcessing) ...[
            SizedBox(width: 4.0),
            CustomProgressIndicator.simple(
              size: 12.0,
              color: _getIconColor(isProcessing: true),
            ),
          ],
          if (widget.suffixIcon != null) ...[
            SizedBox(width: 4.0),
            widget.suffixIcon!,
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_buildExternalLabelWidget() case final label?) label,
        Focus(
          onFocusChange: _onFocusChangeHandler,
          child: TextFormField(
            controller: widget.controller,
            focusNode: _focusNode,
            keyboardType: widget.keyboardType,
            textInputAction: widget.inputAction,
            style: _getTextStyle(),
            decoration: InputDecoration(
              hintText: widget.hintText,
              hintStyle: _getHintTextStyle(),
              prefixIcon: _buildPrefixIconWidget(),
              suffixIcon: _buildSuffixIconWidget(),
              isDense: true,
              filled: true,
              contentPadding: const EdgeInsets.fromLTRB(0.0, 14.0, 12.0, 14.0),
              prefixIconConstraints: const BoxConstraints(
                minWidth: 22.0,
                minHeight: 48.0,
              ),
              suffixIconConstraints: const BoxConstraints(
                minWidth: 40.0,
                minHeight: 48.0,
              ),
              border: _getBorderStyle(),
              enabledBorder: _getBorderStyle(),
              focusedBorder: _getBorderStyle(),
              disabledBorder: _getBorderStyle(),
              fillColor: PaletteColors.textField(),
            ),
            inputFormatters: [
              ...widget.formatters ?? [],
              if (!widget.options.allowSpaces)
                FilteringTextInputFormatter.deny(RegExp(r'\s')),
              if (!widget.options.allowUncommonSymbols)
                UncommonSymbolsInputFormatter(),
              LengthLimitingTextInputFormatter(widget.options.maxLength),
            ],
            cursorColor: PaletteColors.textFieldCursor(),
            cursorWidth: 1.0,
            cursorOpacityAnimates: !kIsWeb,
            maxLengthEnforcement: widget.options.maxLengthEnforcement,
            maxLines: widget.options.maxLines,
            autofillHints: widget.autofillHints,
            enabled: !widget.isDisabled,
            autofocus: widget.isAutofocused,
            onChanged: _onChangedHandler,
            onEditingComplete: widget.onEditingComplete,
            onFieldSubmitted: widget.onFieldSubmitted,
            onTap: widget.onTap,
          ),
        ),
      ],
    );
  }
}

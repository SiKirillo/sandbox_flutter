part of '../../common.dart';

/// Project text field. Replaces [TextField] and [TextFormField].
///
/// Text entry uses [CustomTextInputField]. Do not use [TextField] or
/// [TextFormField]. The field draws the label, error, helper, password toggle,
/// clear button, and processing state. [nextFocusNode] takes focus on submit.
/// Caller [formatters] run before the options formatters, and [maxLength]
/// from [CustomInputFieldOptions] is always applied last (64 by default).
class CustomTextInputField extends StatefulWidget {
  final TextEditingController controller;
  final FocusNode? focusNode, nextFocusNode;
  final String? labelText, hintText, errorText, helperText;
  final Widget? prefixIcon, suffixIcon;
  final bool isDisabled, isAutofocused, isValidField, isProcessing;
  final bool isRequiredField, isProtectedField;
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

  const CustomTextInputField({
    super.key,
    required this.controller,
    this.focusNode,
    this.nextFocusNode,
    this.labelText,
    this.hintText,
    this.errorText,
    this.helperText,
    this.prefixIcon,
    this.suffixIcon,
    this.isDisabled = false,
    this.isAutofocused = false,
    this.isValidField = false,
    this.isProcessing = false,
    this.isRequiredField = false,
    this.isProtectedField = false,
    this.keyboardType = TextInputType.text,
    this.inputAction = TextInputAction.done,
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
  State<CustomTextInputField> createState() => _CustomTextInputFieldState();
}

class _CustomTextInputFieldState extends State<CustomTextInputField> {
  late final FocusNode _focusNode;

  bool _isFocused = false;
  bool _isProtected = false;
  bool _isFieldEmpty = true;

  @override
  void initState() {
    super.initState();
    _focusNode = widget.focusNode ?? FocusNode();
    _isProtected = widget.isProtectedField;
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

  void _onToggleObscureHandler() {
    setState(() {
      _isProtected = !_isProtected;
    });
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

  void _onFocusChangeHandler(bool value) async {
    setState(() {
      _isFocused = value;
    });

    if (widget.onFocusChange != null) {
      widget.onFocusChange!(value);
    }
  }

  KeyEventResult _onKeyEventHandler(FocusNode focus, KeyEvent event) {
    if (event is KeyUpEvent) {
      if (event.logicalKey == LogicalKeyboardKey.goBack) {
        return KeyEventResult.ignored;
      }

      return KeyEventResult.handled;
    }

    final isShiftEnterPressed =
        HardwareKeyboard.instance.isShiftPressed &&
        event.logicalKey == LogicalKeyboardKey.enter;
    final isTabPressed = event.logicalKey == LogicalKeyboardKey.tab;

    if (isShiftEnterPressed || isTabPressed) {
      if (event is KeyRepeatEvent) {
        return KeyEventResult.handled;
      }

      if (isTabPressed && widget.nextFocusNode != null) {
        FocusScope.of(context).requestFocus(widget.nextFocusNode);
      }

      return KeyEventResult.handled;
    }

    return KeyEventResult.ignored;
  }

  TextStyle _getTextStyle() {
    final textStyle = TextTypography.regular16().copyWith(
      color: PaletteColors.textFieldText(),
      decorationThickness: 0.0,
    );

    /// On disabled. Mockup `.field.is-disabled input` is `--fg` at opacity .55,
    /// which lands on the muted export tone.
    if (widget.isDisabled) {
      return textStyle.copyWith(color: PaletteColors.textGray());
    }

    /// On error
    if (widget.errorText != null) {
      return textStyle.copyWith(color: PaletteColors.textFieldError());
    }

    return textStyle;
  }

  TextStyle _getLabelTextStyle() {
    // Mockup `.field label`: 12 / 600 / fg-2, above the control (not floating).
    final textStyle = TextTypography.semiBold12().copyWith(
      color: PaletteColors.text(),
      letterSpacing: 0.01 * 12.0,
      decorationThickness: 0.0,
    );

    if (widget.errorText != null) {
      return textStyle.copyWith(color: PaletteColors.textFieldError());
    }

    return textStyle;
  }

  TextStyle _getHintTextStyle() {
    return TextTypography.regular16().copyWith(
      color: PaletteColors.textGray(),
      decorationThickness: 0.0,
    );
  }

  Color _getIconColor({bool isProtected = false, bool isProcessing = false}) {
    /// On disabled
    if (widget.isDisabled) {
      return PaletteColors.textFieldTextHint();
    }

    /// On protected toggle
    if (isProtected) {
      return _isProtected
          ? PaletteColors.textFieldTextHint()
          : PaletteColors.textFieldText();
    }

    /// On error
    if (widget.errorText != null) {
      return PaletteColors.textFieldError();
    }

    /// Mockup `.spin` uses the accent stroke on the processing field.
    if (isProcessing && widget.isProcessing) {
      return PaletteColors.textFieldFocused();
    }

    /// On focused & default
    return PaletteColors.textFieldTextHint();
  }

  InputBorder _getBorderDecoration({
    bool isFocused = false,
    bool isDisabled = false,
  }) {
    Color? color;
    if (isDisabled) color ??= PaletteColors.buttonBorderAlternative();
    if (widget.errorText != null) color ??= PaletteColors.textFieldError();
    if (isFocused) color ??= PaletteColors.textFieldFocused();

    return OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(12.0)),
      borderSide: BorderSide(
        width: 1.0,
        // Mockup idle border is `--border-soft` (`stroke`).
        color: color ?? PaletteColors.buttonBorderAlternative(),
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
            if (widget.isRequiredField)
              TextSpan(
                text: ' *',
                style: TextStyle(
                  height: 1.0,
                  color: widget.isDisabled
                      ? PaletteColors.textFieldTextHint()
                      : PaletteColors.textFieldRequired(),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget? _buildPrefixIconWidget() {
    if (widget.prefixIcon == null) return null;
    if (!widget.options.showPrefixWhileFocused && _isFocused) return null;
    return Padding(
      padding: EdgeInsets.only(
        left: widget.options.prefixPadding.left,
        right: widget.options.prefixPadding.right,
      ),
      // Keep affix vertically centered in the 48 px field (mockup input-shell).
      child: SizedBox(
        height: 48.0,
        child: Align(
          widthFactor: 1.0,
          alignment: Alignment.center,
          child: widget.prefixIcon,
        ),
      ),
    );
  }

  Widget? _buildSuffixIconWidget() {
    final showClear =
        widget.options.withClearButton && !_isFieldEmpty && _isFocused;
    final showPasswordToggle =
        widget.isProtectedField && widget.options.showPasswordToggle;
    if (!showClear &&
        !widget.isValidField &&
        !widget.isProcessing &&
        !showPasswordToggle &&
        widget.suffixIcon == null) {
      return null;
    }

    return Padding(
      padding: EdgeInsets.only(
        left: widget.options.suffixPadding.left,
        right: widget.options.suffixPadding.right,
      ),
      child: Align(
        widthFactor: 1.0,
        alignment: widget.options.maxLines > 1
            ? Alignment.topCenter
            : Alignment.center,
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
                  size: 32.0,
                  padding: EdgeInsets.all(8.0),
                  borderRadius: BorderRadius.all(Radius.circular(8.0)),
                ),
              ),
            if (widget.isValidField) ...[
              SizedBox(width: 4.0),
              SizedBox(
                width: 18.0,
                height: 18.0,
                child: SvgPicture.asset(
                  ImageConstants.check,
                  width: 16.0,
                  height: 16.0,
                  colorFilter: ColorFilter.mode(
                    PaletteColors.successMark(),
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ],
            if (widget.isProcessing) ...[
              SizedBox(width: 4.0),
              CustomProgressIndicator.simple(
                size: 16.0,
                color: _getIconColor(isProcessing: true),
              ),
            ],
            if (showPasswordToggle) ...[
              if (widget.options.withClearButton &&
                  !_isFieldEmpty &&
                  _isFocused)
                SizedBox(width: 4.0),
              CustomButton.icon(
                content: SvgPicture.asset(
                  ImageConstants.eye,
                  height: 16.0,
                  width: 16.0,
                  colorFilter: ColorFilter.mode(
                    _getIconColor(isProtected: true),
                    BlendMode.srcIn,
                  ),
                ),
                onTap: _onToggleObscureHandler,
                options: CustomButtonOptions(
                  size: 32.0,
                  padding: EdgeInsets.all(8.0),
                  borderRadius: BorderRadius.all(Radius.circular(8.0)),
                ),
              ),
            ],
            if (widget.suffixIcon != null) ...[
              SizedBox(width: 4.0),
              widget.suffixIcon!,
            ],
          ],
        ),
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
          onKeyEvent: _onKeyEventHandler,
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
              fillColor: PaletteColors.textField(),
              contentPadding: SizeConstants.defaultTextInputPadding,
              prefixIconConstraints: const BoxConstraints(
                minWidth: 36.0,
                maxWidth: 72.0,
                minHeight: 48.0,
              ),
              suffixIconConstraints: const BoxConstraints(
                minWidth: 40.0,
                minHeight: 48.0,
              ),
              border: _getBorderDecoration(),
              enabledBorder: _getBorderDecoration(),
              focusedBorder: _getBorderDecoration(isFocused: true),
              disabledBorder: _getBorderDecoration(isDisabled: true),
            ),
            inputFormatters: [
              ...widget.formatters ?? [],
              if (!widget.options.allowSpaces)
                FilteringTextInputFormatter.deny(RegExp(r'\s')),
              if (!widget.options.allowUncommonSymbols)
                UncommonSymbolsInputFormatter(),
              LengthLimitingTextInputFormatter(widget.options.maxLength),
            ],
            cursorColor: _getBorderDecoration(isFocused: true).borderSide.color,
            cursorWidth: 1.0,
            cursorOpacityAnimates: !kIsWeb,
            maxLengthEnforcement: widget.options.maxLengthEnforcement,
            maxLines: widget.options.maxLines,
            autofillHints: widget.autofillHints,
            enabled: !widget.isDisabled,
            obscureText: _isProtected,
            autofocus: widget.isAutofocused,
            onChanged: _onChangedHandler,
            onEditingComplete: widget.onEditingComplete,
            onFieldSubmitted: widget.onFieldSubmitted,
            onTap: widget.onTap,
          ),
        ),
        if (!widget.isDisabled) ...[
          _TextInputFieldHelper(
            text: widget.helperText,
            isShowing: widget.helperText != null && widget.helperText != '',
          ),
          _TextInputFieldError(
            text: widget.errorText,
            isShowing: widget.errorText != null && widget.errorText != '',
          ),
        ],
      ],
    );
  }
}

class _TextInputFieldHelper extends StatefulWidget {
  final String? text;
  final bool isShowing;

  const _TextInputFieldHelper({required this.text, required this.isShowing});

  @override
  State<_TextInputFieldHelper> createState() => _TextInputFieldHelperState();
}

class _TextInputFieldHelperState extends State<_TextInputFieldHelper>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;
  String? _helperText;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: OtherConstants.defaultAnimationDuration,
    );
    _helperText = widget.text;
    if (widget.isShowing) {
      _animationController.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(covariant _TextInputFieldHelper oldWidget) {
    if (widget.isShowing) {
      _animationController.forward();
      _helperText = widget.text;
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

  Widget _buildHelperWidget(BuildContext context) {
    if (_helperText != null && _helperText != '') {
      return CustomText(
        text: _helperText!,
        // Mockup `.field-help`: 12 / muted / line-height 1.35.
        style: TextTypography.regular12().copyWith(
          height: 1.35,
          color: PaletteColors.textGray(),
        ),
        maxLines: 3,
        isVerticalCentered: false,
      );
    }

    return SizedBox();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (_, child) {
        return Container(
          margin: EdgeInsets.only(top: _animationController.value * 6.0),
          child: Opacity(
            opacity: _animationController.value,
            child: Align(
              heightFactor: _animationController.value,
              child: Transform.scale(
                scaleY: _animationController.value,
                child: Row(
                  children: [Expanded(child: _buildHelperWidget(context))],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _TextInputFieldError extends StatefulWidget {
  final String? text;
  final bool isShowing;

  const _TextInputFieldError({required this.text, required this.isShowing});

  @override
  State<_TextInputFieldError> createState() => _TextInputFieldErrorState();
}

class _TextInputFieldErrorState extends State<_TextInputFieldError>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: OtherConstants.defaultAnimationDuration,
    );
    _errorText = widget.text;
    if (widget.isShowing) {
      _animationController.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(covariant _TextInputFieldError oldWidget) {
    if (widget.isShowing) {
      _animationController.forward();
      _errorText = widget.text;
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

  Widget _buildErrorWidget(BuildContext context) {
    if (_errorText != null && _errorText != '') {
      return CustomText(
        text: _errorText!,
        // Mockup `.field-error`: plain 12 px danger ink, not a filled banner.
        style: TextTypography.regular12().copyWith(
          height: 1.35,
          color: PaletteColors.textFieldError(),
        ),
        maxLines: Theme.of(context).inputDecorationTheme.errorMaxLines,
        isVerticalCentered: false,
      );
    }

    return SizedBox();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (_, child) {
        return Container(
          margin: EdgeInsets.only(top: _animationController.value * 6.0),
          child: Opacity(
            opacity: _animationController.value,
            child: Align(
              alignment: Alignment.centerLeft,
              heightFactor: _animationController.value,
              child: Transform.scale(
                scaleY: _animationController.value,
                child: _buildErrorWidget(context),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Shared limits for [CustomTextInputField] and [CustomSearchInputField].
///
/// Newlines and tabs are stripped unless [allowUncommonSymbols] is true.
/// [allowSpaces] false rejects every whitespace character, not just doubles.
/// [maxLength] defaults to 64 and is enforced even when the caller passed
/// formatters. [withClearButton] defaults to true. [showPasswordToggle]
/// defaults to true and draws the password visibility button on a protected
/// field.
class CustomInputFieldOptions {
  final bool allowSpaces, allowUncommonSymbols;
  final bool withClearButton;
  final bool showPasswordToggle;
  final bool showPrefixWhileFocused;
  final MaxLengthEnforcement? maxLengthEnforcement;
  final EdgeInsets prefixPadding, suffixPadding;
  final int maxLength, maxLines;

  const CustomInputFieldOptions({
    this.allowSpaces = true,
    this.allowUncommonSymbols = false,
    this.withClearButton = true,
    this.showPasswordToggle = true,
    this.showPrefixWhileFocused = true,
    this.maxLengthEnforcement,
    this.prefixPadding = const EdgeInsets.fromLTRB(12.0, 0.0, 8.0, 0.0),
    this.suffixPadding = const EdgeInsets.fromLTRB(4.0, 0.0, 8.0, 0.0),
    this.maxLength = 64,
    this.maxLines = 1,
  }) : assert(maxLength >= 0),
       assert(maxLines >= 1);
}

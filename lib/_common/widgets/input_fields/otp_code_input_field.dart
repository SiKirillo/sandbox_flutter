part of '../../common.dart';

/// One-time-code entry with SMS autofill. Replaces a row of [TextField]s.
///
/// Use [CustomOtpCodeInputField] for an OTP. Do not build it from [TextField]s.
/// The value is still several fields; collapsing them to one field is unfinished.
class CustomOtpCodeInputField extends StatefulWidget {
  final String? initialValue;
  final String? errorText;
  final int count;
  final bool isDisabled, isOnError;
  final CustomInputFieldOptions options;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;
  final ValueChanged<bool>? onFocusChange;

  const CustomOtpCodeInputField({
    super.key,
    this.initialValue,
    this.errorText,
    this.count = OtpCodeValidator.minSymbolsRule,
    this.isDisabled = false,
    this.isOnError = false,
    this.options = const CustomInputFieldOptions(),
    this.onChanged,
    this.onFieldSubmitted,
    this.onFocusChange,
  }) : assert(count >= 0);

  static final globalKey = GlobalKey<_CustomOtpCodeInputFieldState>();

  @override
  State<CustomOtpCodeInputField> createState() =>
      _CustomOtpCodeInputFieldState();
}

class _CustomOtpCodeInputFieldState extends State<CustomOtpCodeInputField>
    with sms.CodeAutoFill {
  final _codeControllers = <TextEditingController>[];
  final _codeFocusNodes = <FocusNode>[];

  String? _appSignature;
  bool _isPasteEvent = false;

  @override
  void initState() {
    super.initState();
    final inviteParentCodeFormatted = List<String?>.filled(widget.count, null);
    if (widget.initialValue != null) {
      inviteParentCodeFormatted.setAll(
        0,
        widget.initialValue!.split('').take(widget.count),
      );
    }

    _codeControllers.addAll(
      List.generate(
        widget.count,
        (index) =>
            TextEditingController(text: inviteParentCodeFormatted[index]),
      ),
    );
    _codeFocusNodes.addAll(
      List.generate(
        widget.count,
        (index) => FocusNode()..addListener(_onCellFocusChange),
      ),
    );

    listenForCode();

    sms.SmsAutoFill().getAppSignature.then((signature) {
      setState(() {
        _appSignature = signature;
      });
    });
  }

  @override
  void dispose() {
    for (final node in _codeFocusNodes) {
      node.removeListener(_onCellFocusChange);
      node.dispose();
    }
    for (final controller in _codeControllers) {
      controller.dispose();
    }
    cancel();
    super.dispose();
  }

  void _onCellFocusChange() {
    if (widget.onFocusChange == null) {
      return;
    }
    widget.onFocusChange!(_codeFocusNodes.any((node) => node.hasFocus));
  }

  void clear() {
    for (final controller in _codeControllers) {
      controller.clear();
    }
  }

  @override
  void codeUpdated() {
    for (int i = 0; i < _codeControllers.length; i++) {
      _codeControllers[i].text = code?[i] ?? '';
    }

    if (widget.onChanged != null) {
      widget.onChanged!(
        _codeControllers.map((controller) => controller.value.text).join(),
      );
    }

    final allInputFieldsValue = _codeControllers
        .map((controller) => controller.value.text)
        .join();
    if (_codeControllers.length == allInputFieldsValue.length) {
      FocusManager.instance.primaryFocus?.unfocus();
      _onFieldSubmittedHandler();
    }
  }

  void _onChangedHandler(int index, String value) {
    if (value.length == 1) {
      if (index < _codeControllers.length - 1 && !_isPasteEvent) {
        FocusScope.of(context).requestFocus(_codeFocusNodes[index + 1]);
      }
    }

    if (value.isEmpty && index > 0) {
      FocusScope.of(context).requestFocus(_codeFocusNodes[index - 1]);
      _codeControllers[index - 1].selection = TextSelection.fromPosition(
        TextPosition(offset: _codeControllers[index - 1].text.length),
      );
    }

    if (widget.onChanged != null) {
      widget.onChanged!(
        _codeControllers.map((controller) => controller.value.text).join(),
      );
    }

    _isPasteEvent = false;
    final full = _codeControllers.map((c) => c.value.text).join();
    if (full.length == _codeControllers.length) {
      _onFieldSubmittedHandler();
    }
  }

  void _onEditingCompleteHandler(int index) {
    if (index == _codeControllers.length - 1) {
      FocusManager.instance.primaryFocus?.unfocus();
    } else {
      FocusScope.of(context).requestFocus(_codeFocusNodes[index + 1]);
    }
  }

  void _onFieldSubmittedHandler() {
    if (widget.onFieldSubmitted == null) return;

    final allInputFieldsValue = _codeControllers
        .map((controller) => controller.value.text)
        .join();
    if (_codeControllers.length == allInputFieldsValue.length) {
      widget.onFieldSubmitted!(allInputFieldsValue);
    }
  }

  void _onOverflowHandler(int index, String value) {
    int j = index;
    int x = 0;

    if (value.length > 1) {
      _isPasteEvent = true;

      do {
        _codeControllers[j].text = value[x];
        j++;
        x++;
      } while (j < _codeControllers.length && x < value.length);
    } else {
      if (j >= _codeControllers.length) {
        return;
      }

      do {
        _codeControllers[j].text = value[x];
        j++;
        x++;
      } while (j < math.min(value.length, _codeControllers.length - index - 1));
    }

    if (widget.onChanged != null) {
      widget.onChanged!(
        _codeControllers.map((controller) => controller.value.text).join(),
      );
    }

    final allInputFieldsValue = _codeControllers
        .map((controller) => controller.value.text)
        .join();
    if (_codeControllers.length == allInputFieldsValue.length) {
      FocusManager.instance.primaryFocus?.unfocus();
      _onFieldSubmittedHandler();
    } else {
      FocusScope.of(
        context,
      ).requestFocus(_codeFocusNodes[math.min(j, _codeControllers.length - 1)]);
    }
  }

  KeyEventResult _onKeyEventHandler(int index, KeyEvent event) {
    if (event is KeyUpEvent) {
      return KeyEventResult.handled;
    }

    if (event.logicalKey == LogicalKeyboardKey.goBack) {
      FocusManager.instance.primaryFocus?.unfocus();
      return KeyEventResult.handled;
    }

    final isBackspacePressed = event.logicalKey == LogicalKeyboardKey.backspace;
    if (isBackspacePressed) {
      if (event is KeyRepeatEvent) {
        return KeyEventResult.handled;
      }

      if (index > 0 && _codeControllers[index].value.text.isEmpty) {
        FocusScope.of(context).requestFocus(_codeFocusNodes[index - 1]);
      }
    }

    return KeyEventResult.ignored;
  }

  List<Widget> _buildInputFieldBody() {
    final inputFieldElements = <Widget>[];
    for (int i = 0; i < _codeControllers.length; i++) {
      // Mockup `.otp-row`: equal columns, 8 px gap, 48 px cells.
      inputFieldElements.add(
        Expanded(
          child: SizedBox(
            height: 48.0,
            child: _OtpCodeInputTextField(
              key: ValueKey(_codeControllers[i].hashCode),
              controller: _codeControllers[i],
              focusNode: _codeFocusNodes[i],
              isDisabled: widget.isDisabled,
              isOnError: widget.errorText != null || widget.isOnError,
              inputAction: i == _codeControllers.length - 1
                  ? TextInputAction.send
                  : TextInputAction.next,
              onChanged: (value) => _onChangedHandler(i, value),
              onEditingComplete: () => _onEditingCompleteHandler(i),
              onFieldSubmitted: (value) => _onFieldSubmittedHandler(),
              onOverflow: (value) => _onOverflowHandler(i, value),
              onKeyEvent: (event) => _onKeyEventHandler(i, event),
            ),
          ),
        ),
      );

      if (i + 1 < _codeControllers.length) {
        inputFieldElements.add(SizedBox(width: 8.0));
      }
    }

    return inputFieldElements;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          color: PaletteColors.transparent(),
          child: Row(children: _buildInputFieldBody()),
        ),
        if (widget.errorText != null)
          Padding(
            padding: const EdgeInsets.only(top: 6.0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: CustomText(
                text: widget.errorText!,
                style: TextTypography.regular12().copyWith(
                  height: 1.35,
                  color: PaletteColors.textFieldError(),
                ),
                isVerticalCentered: false,
              ),
            ),
          ),
      ],
    );
  }
}

class _OtpCodeInputTextField extends StatefulWidget {
  final TextEditingController controller;
  final FocusNode? focusNode;
  final bool isDisabled, isOnError;
  final TextInputAction inputAction;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onEditingComplete;
  final VoidCallback? onTap;
  final ValueChanged<String>? onFieldSubmitted;
  final ValueChanged<bool>? onFocusChange;
  final ValueChanged<String>? onOverflow;
  final Function(KeyEvent)? onKeyEvent;

  const _OtpCodeInputTextField({
    super.key,
    required this.controller,
    this.focusNode,
    this.isDisabled = false,
    this.isOnError = false,
    this.inputAction = TextInputAction.done,
    this.onChanged,
    this.onEditingComplete,
    this.onTap,
    this.onFieldSubmitted,
    this.onFocusChange,
    this.onOverflow,
    this.onKeyEvent,
  });

  @override
  State<_OtpCodeInputTextField> createState() => _OtpCodeInputTextFieldState();
}

class _OtpCodeInputTextFieldState extends State<_OtpCodeInputTextField> {
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _focusNode = widget.focusNode ?? FocusNode();
    widget.controller.addListener(_checkInputFieldStatus);
    _checkInputFieldStatus();
  }

  @override
  void dispose() {
    widget.controller.removeListener(_checkInputFieldStatus);
    if (widget.focusNode == null) {
      _focusNode.dispose();
    }
    super.dispose();
  }

  void _checkInputFieldStatus() {
    if (!mounted) return;
    setState(() {});
  }

  void _onChangedHandler(String value) {
    if (widget.onChanged != null) {
      widget.onChanged!(value);
    }
  }

  void _onFocusChangeHandler(bool value) {
    if (widget.onFocusChange != null) {
      widget.onFocusChange!(value);
    }
  }

  void _onOverflowHandler(String value) {
    if (widget.onOverflow != null) {
      widget.onOverflow!(value);
    }
  }

  KeyEventResult _onKeyEventHandler(FocusNode focus, KeyEvent event) {
    if (widget.onKeyEvent != null) {
      return widget.onKeyEvent!(event);
    }

    return KeyEventResult.ignored;
  }

  TextStyle _getTextStyle() {
    // Mockup `.otp-cell`: 16 / ~650, centered.
    final textStyle = TextTypography.semiBold16().copyWith(
      color: PaletteColors.textFieldText(),
      height: 1.0,
      decorationThickness: 0.0,
    );

    if (widget.isDisabled) {
      return textStyle.copyWith(color: PaletteColors.textFieldTextHint());
    }

    return textStyle;
  }

  InputBorder _getBorderDecoration({
    bool isFocused = false,
    bool isDisabled = false,
  }) {
    Color? color;
    if (isDisabled) color ??= PaletteColors.buttonBorderAlternative();
    if (widget.isOnError) color ??= PaletteColors.textFieldError();
    if (isFocused) color ??= PaletteColors.textFieldFocused();

    return OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(12.0)),
      borderSide: BorderSide(
        width: 1.0,
        color: color ?? PaletteColors.buttonBorderAlternative(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      onFocusChange: _onFocusChangeHandler,
      onKeyEvent: _onKeyEventHandler,
      child: TextFormField(
        controller: widget.controller,
        focusNode: _focusNode,
        keyboardType: TextInputType.number,
        textInputAction: widget.inputAction,
        style: _getTextStyle(),
        decoration: InputDecoration(
          isDense: true,
          filled: true,
          border: _getBorderDecoration(),
          enabledBorder: _getBorderDecoration(),
          focusedBorder: _getBorderDecoration(isFocused: true),
          disabledBorder: _getBorderDecoration(isDisabled: true),
          contentPadding: const EdgeInsets.symmetric(vertical: 14.0),
          fillColor: PaletteColors.textField(),
        ),

        /// Don't ruin formatters order
        inputFormatters: [
          FilteringTextInputFormatter.deny(RegExp(r'\s')),
          FilteringTextInputFormatter.allow(RegExp(r'\d')),
          UncommonSymbolsInputFormatter(),
          OverflowInputFormatter(maxSymbols: 1, onOverflow: _onOverflowHandler),
          LengthLimitingTextInputFormatter(1),
        ],
        cursorColor: widget.isOnError
            ? PaletteColors.textFieldError()
            : PaletteColors.textFieldCursor(),
        cursorWidth: 1.0,
        cursorOpacityAnimates: !kIsWeb,
        maxLines: 1,
        textAlign: TextAlign.center,
        enabled: !widget.isDisabled,
        onChanged: _onChangedHandler,
        onEditingComplete: widget.onEditingComplete,
        onTap: widget.onTap,
        onFieldSubmitted: widget.onFieldSubmitted,
      ),
    );
  }
}

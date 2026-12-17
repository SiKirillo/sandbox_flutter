part of '../../common.dart';

/// Synchronous field check.
///
/// [call] returns a translated error or null. Null means the value is accepted.
/// The built-in validators treat an empty string as accepted; a required-field
/// check is separate.
abstract class Validator<Params> {
  String? call(Params inputValue);
}

/// Asynchronous field check with the same contract as [Validator].
///
/// Null means accepted. Use this when the check has to wait, not to duplicate
/// a synchronous rule.
abstract class AsyncValidator<Params> {
  Future<String?> call(Params inputValue);
}

/// Name rule: letters (Latin or Cyrillic), digits, space, hyphen, and underscore.
///
/// Shorter than [minSymbols] (default 3) fails. An empty value is accepted.
class NameValidator extends Validator<String> {
  static final uniqueNameFormat = RegExp(r'[a-zA-Zа-яА-ЯіІўЎёЁ\-_\s\d]+');
  static const minSymbolsRule = 3;

  final int minSymbols;

  NameValidator({
    this.minSymbols = minSymbolsRule,
  });

  @override
  String? call(String? inputValue) {
    if (inputValue == null || inputValue.isEmpty || inputValue == '') {
      return null;
    }

    if (!uniqueNameFormat.hasMatch(inputValue)) {
      return 'errors.validators.name.unique_format'.tr();
    }

    if (inputValue.length < minSymbols) {
      return 'errors.validators.name.min_symbols'.plural(minSymbols, namedArgs: {'quantity': '$minSymbols'});
    }

    return null;
  }
}

/// Expects the validation shape from [PhoneNumberFormatter.formatForValidation].
///
/// That shape is `+000 (XX) XXX-XX-XX` and can diverge from what the formatter
/// shows while the user is still typing. An empty value and the bare `+000`
/// prefix are accepted.
class PhoneNumberValidator extends Validator<String> {
  static final uniquePhoneFormat = RegExp(r'\+{1}\d{3}\s{1}\({1}\d{2}\){1}\s{1}\d{3}\-{1}\d{2}\-{1}\d{2}');

  @override
  String? call(String? inputValue) {
    if (inputValue == null || inputValue.isEmpty || inputValue.trim() == PhoneNumberFormatter.phoneNumberPrefix) {
      return null;
    }

    if (!uniquePhoneFormat.hasMatch(inputValue)) {
      return 'errors.validators.phone.unique_format'.tr();
    }

    return null;
  }
}

/// Password rule: at least one digit, one Latin letter, and one symbol.
///
/// The caller picks [minSymbols]. The named constants are 8 for a seller and
/// 12 for an auditor or TMR. The max is 64. An empty value is accepted.
class PasswordCodeValidator extends Validator<String> {
  static final atLeastOneDigitRule = RegExp(r'[\d]{1,}');
  static final atLeastOneLetterRule = RegExp(r'[a-zA-Z]{1,}');
  static final atLeastOneSymbolRule = RegExp(r'[\!\#\$\%\&\(\)\*\+\,\-\–\.\/\\\:\;\<\=\>\?\@\[\]\^\_\{\}\|\~]{1,}');

  static const minSymbolsRuleAuditor = 12;
  static const minSymbolsRuleSeller = 8;
  static const minSymbolsRuleTmr = 12;
  static const maxSymbolsRule = 64;

  final int minSymbols;
  final int maxSymbols;

  PasswordCodeValidator({
    required this.minSymbols,
    this.maxSymbols = maxSymbolsRule,
  });

  @override
  String? call(String? inputValue) {
    if (inputValue == null || inputValue.isEmpty || inputValue == '') {
      return null;
    }

    final isHasMatch = atLeastOneDigitRule.hasMatch(inputValue) &&
        atLeastOneLetterRule.hasMatch(inputValue) &&
        atLeastOneSymbolRule.hasMatch(inputValue);
    if (!isHasMatch) {
      return 'errors.validators.password.unique_format'.tr();
    }

    if (inputValue.length < minSymbols) {
      return 'errors.validators.password.min_symbols'.plural(minSymbols, namedArgs: {'quantity': '$minSymbols'});
    }

    if (inputValue.length > maxSymbols) {
      return 'errors.validators.password.max_symbols'.plural(maxSymbols, namedArgs: {'quantity': '$maxSymbols'});
    }

    return null;
  }
}

/// Checks that the repeated password matches [compareWith] after trimming.
///
/// An empty value, or an empty [compareWith], is accepted. The failure text
/// says the passwords differ.
class RepeatPasswordCodeValidator extends Validator<String> {
  final String compareWith;

  RepeatPasswordCodeValidator({
    required this.compareWith,
  });

  @override
  String? call(String? inputValue) {
    if (inputValue == null || inputValue.isEmpty || inputValue == '') {
      return null;
    }

    if (compareWith.isEmpty) {
      return null;
    }

    if (compareWith.trim() != inputValue.trim()) {
      return 'errors.validators.password.not_equal'.tr();
    }

    return null;
  }
}

/// Checks that a new password is different from [compareWith] after trimming.
///
/// An empty value, or an empty [compareWith], is accepted. Use this when a
/// password change must not reuse the current one.
class NotEqualPasswordCodeValidator extends Validator<String> {
  final String compareWith;

  NotEqualPasswordCodeValidator({
    required this.compareWith,
  });

  @override
  String? call(String? inputValue) {
    if (inputValue == null || inputValue.isEmpty || inputValue == '') {
      return null;
    }

    if (compareWith.isEmpty) {
      return null;
    }

    if (compareWith.trim() == inputValue.trim()) {
      return 'errors.validators.password.are_equal'.tr();
    }

    return null;
  }
}

/// OTP length check. Default minimum is 6 characters.
///
/// The pattern looks for a digit run anywhere in the string; it is not anchored
/// to the whole value. An empty value is accepted.
class OtpCodeValidator extends Validator<String> {
  static final uniquePinFormat = RegExp(r'\d+');
  static const minSymbolsRule = 6;

  final int minSymbols;

  OtpCodeValidator({
    this.minSymbols = minSymbolsRule,
  });

  @override
  String? call(String? inputValue) {
    if (inputValue == null || inputValue.isEmpty || inputValue == '') {
      return null;
    }

    if (!uniquePinFormat.hasMatch(inputValue)) {
      return 'errors.validators.otp_code.unique_format'.tr();
    }

    if (inputValue.length < minSymbols) {
      return 'errors.validators.otp_code.min_symbols'.plural(minSymbols, namedArgs: {'quantity': '$minSymbols'});
    }

    return null;
  }
}

/// Checks that `coefficient * amount` does not exceed [availablePoints].
///
/// Non-digits are stripped before parsing. An empty value is accepted. This
/// is the certificate top-up rule, not a general money parser.
class SumValidator extends Validator<String> {
  final int availablePoints;
  final int coefficient;

  SumValidator(this.availablePoints, this.coefficient);

  @override
  String? call(String? inputValue) {
    if (inputValue == null || inputValue.isEmpty) {
      return null;
    }

    final sum = int.tryParse(inputValue.replaceAll(RegExp(r'[^0-9]'), ''));
    if (sum == null) {
      return 'certificates.top_up_section.bottom_sheet.invalid_number'.tr();
    }

    final coefficientSum = coefficient * sum;
    if (coefficientSum > availablePoints) {
      final formattedPoints = availablePoints;
      return 'certificates.top_up_section.bottom_sheet.invalid_amount'.plural(formattedPoints, namedArgs: {'amount': formattedPoints.toFormattedWithDots()}).tr();
    }

    return null;
  }
}

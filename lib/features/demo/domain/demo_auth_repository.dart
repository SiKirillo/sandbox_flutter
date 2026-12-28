part of '../demo.dart';

enum DemoAuthError {
  emptyName,
  shortPassword,
  passwordMismatch,
  nameTaken,
  wrongPassword,
}

final class DemoAccount {
  final String name;
  final String passwordHash;

  const DemoAccount({required this.name, required this.passwordHash});
}

/// Local demo accounts. Passwords are stored as SHA-256 hex, never as plaintext.
final class DemoAuthRepository {
  static const minPasswordLength = 4;
  static const _guestMarker = 'guest';
  static const _accountsKey =
      '${CustomPreferencesDatasource.safeKey}demo.accounts';
  static const _sessionKey = 'demo.session';
  static const _onboardingKey =
      '${CustomPreferencesDatasource.safeKey}demo.onboarding_done';

  AppPreferencesStorage get _prefs => locator<AppPreferencesStorage>();
  bool _corruptAccountsNotified = false;

  static String hashPassword(String password) {
    return sha256.convert(utf8.encode(password)).toString();
  }

  static DemoAuthError? validateRegistration({
    required String name,
    required String password,
    required String confirmPassword,
    required List<DemoAccount> existing,
  }) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return DemoAuthError.emptyName;
    }
    if (password.trim().isEmpty || password.length < minPasswordLength) {
      return DemoAuthError.shortPassword;
    }
    if (password != confirmPassword) {
      return DemoAuthError.passwordMismatch;
    }
    final taken = existing.any(
      (account) => account.name.toLowerCase() == trimmed.toLowerCase(),
    );
    if (taken) {
      return DemoAuthError.nameTaken;
    }
    return null;
  }

  static DemoAuthError? validateLogin({
    required String name,
    required String password,
    required List<DemoAccount> existing,
  }) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return DemoAuthError.emptyName;
    }
    if (password.trim().isEmpty) {
      return DemoAuthError.wrongPassword;
    }

    DemoAccount? account;
    for (final item in existing) {
      if (item.name.toLowerCase() == trimmed.toLowerCase()) {
        account = item;
        break;
      }
    }
    if (account == null) {
      return DemoAuthError.wrongPassword;
    }
    if (account.passwordHash != hashPassword(password)) {
      return DemoAuthError.wrongPassword;
    }
    return null;
  }

  bool get isOnboardingDone => _prefs.read(_onboardingKey) == true;

  bool get hasSession {
    final raw = _prefs.read(_sessionKey);
    return raw is String && raw.isNotEmpty;
  }

  bool get isGuest => _prefs.read(_sessionKey) == _guestMarker;

  bool get hasAccounts => _readAccounts().isNotEmpty;

  /// Null for a guest session or when signed out.
  String? get displayName {
    final raw = _prefs.read(_sessionKey);
    if (raw is! String || !raw.startsWith('user:')) {
      return null;
    }
    final name = raw.substring(5);
    if (name.isEmpty) {
      return null;
    }
    return name;
  }

  Future<void> markOnboardingDone() {
    return _prefs.write(_onboardingKey, true);
  }

  /// Mockup sign-in is prefilled with this local demo account.
  Future<void> ensureMockupAccount() async {
    final existing = _readAccounts();
    final hasAccount = existing.any(
      (account) => account.name.toLowerCase() == 'alex rivera',
    );
    if (hasAccount) {
      return;
    }
    existing.add(
      DemoAccount(
        name: 'Alex Rivera',
        passwordHash: hashPassword('sandboxdemo'),
      ),
    );
    await _writeAccounts(existing);
  }

  Future<void> signInAsGuest() {
    return _prefs.write(_sessionKey, _guestMarker);
  }

  Future<void> clearSession() {
    return _prefs.delete(_sessionKey);
  }

  Future<DemoAuthError?> register({
    required String name,
    required String password,
    required String confirmPassword,
  }) async {
    final existing = _readAccounts();
    final error = validateRegistration(
      name: name,
      password: password,
      confirmPassword: confirmPassword,
      existing: existing,
    );
    if (error != null) {
      return error;
    }

    final trimmed = name.trim();
    existing.add(
      DemoAccount(name: trimmed, passwordHash: hashPassword(password)),
    );
    await _writeAccounts(existing);
    await _prefs.write(_sessionKey, 'user:$trimmed');
    return null;
  }

  Future<DemoAuthError?> login({
    required String name,
    required String password,
  }) async {
    final existing = _readAccounts();
    final error = validateLogin(
      name: name,
      password: password,
      existing: existing,
    );
    if (error != null) {
      return error;
    }

    final trimmed = name.trim();
    DemoAccount? account;
    for (final item in existing) {
      if (item.name.toLowerCase() == trimmed.toLowerCase()) {
        account = item;
        break;
      }
    }
    await _prefs.write(_sessionKey, 'user:${account!.name}');
    return null;
  }

  void _noteCorruptAccounts(Object error) {
    LoggerService.logWarning(
      'DemoAuthRepository -> failed to read accounts: $error',
    );
    if (_corruptAccountsNotified) {
      return;
    }
    _corruptAccountsNotified = true;
    locator<InAppNotificationProvider>().addNotification(
      InAppNotificationData.warning(
        message: 'demo.error.accounts_corrupt'.tr(),
      ),
    );
  }

  List<DemoAccount> _readAccounts() {
    final raw = _prefs.read(_accountsKey);
    if (raw is! String || raw.isEmpty) {
      return [];
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        _noteCorruptAccounts('accounts payload is not a list');
        return [];
      }
      return decoded.map((item) {
        final map = item as Map;
        return DemoAccount(
          name: map['name'] as String,
          passwordHash: map['hash'] as String,
        );
      }).toList();
    } on Object catch (error) {
      _noteCorruptAccounts(error);
      return [];
    }
  }

  Future<void> _writeAccounts(List<DemoAccount> accounts) {
    final encoded = jsonEncode([
      for (final account in accounts)
        {'name': account.name, 'hash': account.passwordHash},
    ]);
    _corruptAccountsNotified = false;
    return _prefs.write(_accountsKey, encoded);
  }
}

extension DemoAuthErrorMessage on DemoAuthError {
  String get messageKey {
    return switch (this) {
      DemoAuthError.emptyName => 'demo.error.empty_name',
      DemoAuthError.shortPassword => 'demo.error.short_password',
      DemoAuthError.passwordMismatch => 'demo.error.password_mismatch',
      DemoAuthError.nameTaken => 'demo.error.name_taken',
      DemoAuthError.wrongPassword => 'demo.error.wrong_password',
    };
  }
}

import 'package:flutter_test/flutter_test.dart';
import 'package:sandbox_flutter/features/demo/demo.dart';

void main() {
  group('DemoAuthRepository rules', () {
    test('hash is stable sha256 hex and not the password', () {
      final hash = DemoAuthRepository.hashPassword('secret');
      expect(hash, hasLength(64));
      expect(hash, isNot('secret'));
      expect(hash, DemoAuthRepository.hashPassword('secret'));
    });

    test('registration rejects empty name, short password, mismatch, and duplicate', () {
      expect(
        DemoAuthRepository.validateRegistration(
          name: '  ',
          password: 'abcd',
          confirmPassword: 'abcd',
          existing: const [],
        ),
        DemoAuthError.emptyName,
      );
      expect(
        DemoAuthRepository.validateRegistration(
          name: 'Ada',
          password: 'abc',
          confirmPassword: 'abc',
          existing: const [],
        ),
        DemoAuthError.shortPassword,
      );
      expect(
        DemoAuthRepository.validateRegistration(
          name: 'Ada',
          password: 'abcd',
          confirmPassword: 'abce',
          existing: const [],
        ),
        DemoAuthError.passwordMismatch,
      );
      expect(
        DemoAuthRepository.validateRegistration(
          name: 'ada',
          password: 'abcd',
          confirmPassword: 'abcd',
          existing: const [DemoAccount(name: 'Ada', passwordHash: 'x')],
        ),
        DemoAuthError.nameTaken,
      );
      expect(
        DemoAuthRepository.validateRegistration(
          name: 'Ada',
          password: '    ',
          confirmPassword: '    ',
          existing: const [],
        ),
        DemoAuthError.shortPassword,
      );
    });

    test('login uses one error for unknown name and wrong password', () {
      final accounts = [
        DemoAccount(
          name: 'Ada',
          passwordHash: DemoAuthRepository.hashPassword('abcd'),
        ),
      ];

      expect(
        DemoAuthRepository.validateLogin(
          name: 'Missing',
          password: 'abcd',
          existing: accounts,
        ),
        DemoAuthError.wrongPassword,
      );
      expect(
        DemoAuthRepository.validateLogin(
          name: 'Ada',
          password: 'wrong',
          existing: accounts,
        ),
        DemoAuthError.wrongPassword,
      );
      expect(
        DemoAuthRepository.validateLogin(
          name: 'Ada',
          password: 'abcd',
          existing: accounts,
        ),
        isNull,
      );
    });
  });
}

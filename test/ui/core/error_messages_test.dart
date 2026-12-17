import 'dart:io';

import 'package:arsita_mobile/data/services/api/api_exception.dart';
import 'package:arsita_mobile/ui/core/strings/app_strings.dart';
import 'package:arsita_mobile/ui/core/strings/error_messages.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ErrorMessages', () {
    test('every code in the api-contract error table has a message', () {
      final contract = File('.agents/docs/api-contract.md').readAsStringSync();
      final section = contract.split('## Error codes')[1].split('\n## ')[0];
      final found = <String>{};
      for (final line in section.split('\n')) {
        if (!line.startsWith('|')) continue;
        final cells = line.split('|');
        if (cells.length < 3) continue;
        found.addAll(
          RegExp(r'`([A-Z_]+)`').allMatches(cells[2]).map((m) => m.group(1)!),
        );
      }
      expect(found, isNotEmpty);
      expect(found.length, greaterThanOrEqualTo(24));
      for (final code in found) {
        expect(ErrorMessages.byCode[code], isNotNull, reason: code);
      }
    });

    test('no message is empty', () {
      ErrorMessages.byCode.forEach((code, text) {
        expect(text.trim(), isNotEmpty, reason: code);
      });
    });

    test('every ApiErrorCode constant is mapped', () {
      const all = [
        ApiErrorCode.offline,
        ApiErrorCode.timeout,
        ApiErrorCode.unreadableResponse,
        ApiErrorCode.missingConfiguration,
        ApiErrorCode.invalidInput,
        ApiErrorCode.invalidRequest,
        ApiErrorCode.sessionExpired,
        ApiErrorCode.invalidPin,
        ApiErrorCode.deviceMismatch,
        ApiErrorCode.invalidQr,
        ApiErrorCode.outsideRadius,
        ApiErrorCode.locationInactive,
        ApiErrorCode.gpsBlocked,
        ApiErrorCode.leaveNotPending,
        ApiErrorCode.notFound,
        ApiErrorCode.methodNotAllowed,
        ApiErrorCode.qrUsed,
        ApiErrorCode.qrInactive,
        ApiErrorCode.scanCooldown,
        ApiErrorCode.minWork,
        ApiErrorCode.leaveOverlap,
        ApiErrorCode.unsupportedMediaType,
        ApiErrorCode.pinLimit,
        ApiErrorCode.payrollPending,
        ApiErrorCode.unavailable,
        ApiErrorCode.readOnly,
        ApiErrorCode.txDeadlock,
        ApiErrorCode.leaveSchemaPending,
        ApiErrorCode.validationError,
        ApiErrorCode.fieldNotEditable,
        ApiErrorCode.notEligible,
        ApiErrorCode.profileSchemaPending,
        ApiErrorCode.pinUnavailable,
        ApiErrorCode.oldPinMismatch,
        ApiErrorCode.pinSchemaPending,
        ApiErrorCode.photoRequired,
        ApiErrorCode.photoTooLarge,
        ApiErrorCode.photoInvalid,
        ApiErrorCode.photoNotFound,
        ApiErrorCode.nipMissing,
        ApiErrorCode.slipNotVerified,
        ApiErrorCode.slipTypeUnsupported,
        ApiErrorCode.slipSchemaPending,
        ApiErrorCode.slipUnavailable,
        ApiErrorCode.simrsUnavailable,
        ApiErrorCode.manualDisabled,
      ];
      expect(ErrorMessages.byCode.keys.toSet(), all.toSet());
    });

    test('countdown codes fill the seconds', () {
      expect(
        ErrorMessages.forCode(ApiErrorCode.scanCooldown, retryAfterSeconds: 30),
        'Tunggu 30 detik sebelum bisa absen lagi.',
      );
      expect(
        ErrorMessages.forCode(ApiErrorCode.pinLimit, retryAfterSeconds: 12),
        contains('12 detik'),
      );
    });

    test('countdown codes without seconds never show a placeholder', () {
      for (final code in [
        ApiErrorCode.scanCooldown,
        ApiErrorCode.minWork,
        ApiErrorCode.pinLimit,
      ]) {
        final text = ErrorMessages.forCode(code);
        expect(text, isNot(contains('{')), reason: code);
        expect(text, contains('beberapa saat'), reason: code);
      }
    });

    test('unknown code falls back to the generic text', () {
      expect(ErrorMessages.forCode('SOMETHING_NEW'), ErrorMessages.generic);
      expect(ErrorMessages.generic, AppStrings.errorDefault);
    });

    test('payslip pending uses the exact contract sentence', () {
      expect(
        ErrorMessages.forCode(ApiErrorCode.payrollPending),
        'Slip gaji belum tersedia',
      );
    });

    test(
      'payslip codes that mean "not set up" say the exact contract sentence',
      () {
        for (final code in [
          ApiErrorCode.slipSchemaPending,
          ApiErrorCode.slipUnavailable,
        ]) {
          expect(ErrorMessages.forCode(code), 'Slip gaji belum tersedia');
        }
      },
    );

    test('a refused write says so and is not the generic retry text', () {
      expect(
        ErrorMessages.forCode(ApiErrorCode.readOnly),
        isNot(ErrorMessages.forCode(ApiErrorCode.unavailable)),
      );
    });

    test('forException uses the exception code and countdown', () {
      const error = ApiException(
        code: ApiErrorCode.scanCooldown,
        message: 'server text',
        retryAfterSeconds: 7,
      );
      expect(ErrorMessages.forException(error), contains('7 detik'));
    });
  });
}

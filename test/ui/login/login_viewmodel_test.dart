import 'dart:async';

import 'package:arsita_mobile/data/repositories/session/session_repository.dart';
import 'package:arsita_mobile/data/services/api/api_exception.dart';
import 'package:arsita_mobile/ui/core/strings/error_messages.dart';
import 'package:arsita_mobile/ui/login/view_models/login_viewmodel.dart';
import 'package:arsita_mobile/utils/result.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../testing/fakes/fake_server_status_repository.dart';
import '../../../testing/fakes/fake_session_repository.dart';

class _ControlledSessionRepository extends FakeSessionRepository {
  _ControlledSessionRepository()
    : super(initialStatus: SessionStatus.signedOut);

  Completer<Result<void>>? pendingLogin;

  @override
  Future<Result<void>> loginWithPin(String pin) {
    submittedPins.add(pin);
    final completer = Completer<Result<void>>();
    pendingLogin = completer;
    return completer.future;
  }
}

void main() {
  group('LoginViewModel', () {
    test(
      'submits once on sixth digit and ignores digits while sending',
      () async {
        final repo = _ControlledSessionRepository();
        final vm = LoginViewModel(sessionRepository: repo);
        addTearDown(vm.dispose);

        for (final d in ['1', '2', '3', '4', '5']) {
          vm.appendDigit(d);
        }
        expect(repo.submittedPins, isEmpty);
        expect(vm.isSubmitting, isFalse);

        vm.appendDigit('6');
        expect(repo.submittedPins, ['123456']);
        expect(vm.isSubmitting, isTrue);

        vm.appendDigit('7');
        vm.backspace();
        vm.clearPin();
        expect(repo.submittedPins, ['123456']);

        repo.pendingLogin!.complete(const Result.ok(null));
        await Future<void>.delayed(Duration.zero);
        expect(vm.isSubmitting, isFalse);
        expect(vm.loginSuccess, isTrue);
      },
    );

    test(
      'clears dots on INVALID_PIN and maps message via ErrorMessages',
      () async {
        final repo =
            FakeSessionRepository(initialStatus: SessionStatus.signedOut)
              ..nextLoginResult = const Result.error(
                ApiException(
                  code: ApiErrorCode.invalidPin,
                  message: 'raw server message',
                ),
              );
        final vm = LoginViewModel(sessionRepository: repo);
        addTearDown(vm.dispose);

        for (final d in ['1', '1', '1', '1', '1', '1']) {
          vm.appendDigit(d);
        }
        await Future<void>.delayed(Duration.zero);

        expect(vm.pin, isEmpty);
        expect(vm.errorMessage, ErrorMessages.forCode(ApiErrorCode.invalidPin));
      },
    );

    test(
      'disables keypad on PIN_LIMIT with countdown and clears when timer ends',
      () async {
        final repo =
            FakeSessionRepository(
                initialStatus: SessionStatus.signedOut,
                initialDeviceId: 'DEV-BOUND-99',
              )
              ..nextLoginResult = const Result.error(
                ApiException(
                  code: ApiErrorCode.pinLimit,
                  message: 'raw rate limit',
                  retryAfterSeconds: 2,
                ),
              );
        final vm = LoginViewModel(sessionRepository: repo);
        addTearDown(vm.dispose);

        for (final d in ['1', '2', '3', '4', '5', '6']) {
          vm.appendDigit(d);
        }
        await Future<void>.delayed(Duration.zero);

        expect(vm.isKeypadDisabled, isTrue);
        expect(vm.lockoutSecondsRemaining, 2);
        expect(
          vm.errorMessage,
          ErrorMessages.forCode(ApiErrorCode.pinLimit, retryAfterSeconds: 2),
        );

        await Future<void>.delayed(const Duration(milliseconds: 1100));
        expect(vm.lockoutSecondsRemaining, 1);
        expect(
          vm.errorMessage,
          ErrorMessages.forCode(ApiErrorCode.pinLimit, retryAfterSeconds: 1),
        );

        await Future<void>.delayed(const Duration(milliseconds: 1100));
        expect(vm.lockoutSecondsRemaining, 0);
        expect(vm.isKeypadDisabled, isFalse);
        expect(vm.errorMessage, isNull);
      },
    );

    test('exposes device ID and guidance on DEVICE_MISMATCH', () async {
      final repo =
          FakeSessionRepository(
              initialStatus: SessionStatus.signedOut,
              initialDeviceId: 'DEV-BOUND-99',
            )
            ..nextLoginResult = const Result.error(
              ApiException(
                code: ApiErrorCode.deviceMismatch,
                message: 'raw mismatch',
              ),
            );
      final vm = LoginViewModel(sessionRepository: repo);
      addTearDown(vm.dispose);

      for (final d in ['1', '2', '3', '4', '5', '6']) {
        vm.appendDigit(d);
      }
      await Future<void>.delayed(Duration.zero);

      expect(vm.boundDeviceId, 'DEV-BOUND-99');
      expect(
        vm.errorMessage,
        ErrorMessages.forCode(ApiErrorCode.deviceMismatch),
      );
    });

    group('DEVICE_MISMATCH reasons', () {
      const texts = {
        'bound_other_device':
            'Akun ini sudah terikat ke perangkat lain. Hubungi Admin untuk melepas perangkat.',
        'device_used_by_other':
            'Perangkat ini sudah terikat ke akun pegawai lain. Hubungi Admin untuk melepas perangkat ini.',
        'invalid_device_id':
            'ID perangkat tidak dapat dipakai. Pasang ulang aplikasi, atau hubungi Admin bila masih terjadi.',
      };

      for (final entry in texts.entries) {
        test(
          '${entry.key} shows its sentence, the title and the device ID',
          () async {
            final repo =
                FakeSessionRepository(
                    initialStatus: SessionStatus.signedOut,
                    initialDeviceId: 'DEV-BOUND-99',
                  )
                  ..nextLoginResult = Result.error(
                    ApiException(
                      code: ApiErrorCode.deviceMismatch,
                      message: 'SERVER-TEXT',
                      reason: entry.key,
                    ),
                  );
            final vm = LoginViewModel(sessionRepository: repo);
            addTearDown(vm.dispose);

            for (final d in ['1', '2', '3', '4', '5', '6']) {
              vm.appendDigit(d);
            }
            await Future<void>.delayed(Duration.zero);

            expect(vm.errorMessage, entry.value);
            expect(vm.errorTitle, 'Perangkat Tidak Cocok');
            expect(vm.boundDeviceId, 'DEV-BOUND-99');
          },
        );
      }

      test(
        'after a forced sign-out, session_device_changed shows its sentence',
        () {
          final repo = FakeSessionRepository(
            initialStatus: SessionStatus.signedOut,
            initialSessionLostReason: const ApiException(
              code: ApiErrorCode.deviceMismatch,
              message: 'SERVER-TEXT',
              reason: 'session_device_changed',
            ),
          );
          final vm = LoginViewModel(sessionRepository: repo);
          addTearDown(vm.dispose);

          expect(
            vm.errorMessage,
            'Perangkat tidak sesuai dengan sesi Anda. Silakan masuk kembali.',
          );
        },
      );
    });

    group('server checker', () {
      test('is ready, with no call, when no checker is given', () {
        final vm = LoginViewModel(sessionRepository: FakeSessionRepository());
        addTearDown(vm.dispose);
        expect(vm.serverState, ServerCheckState.ready);
      });

      test(
        'checks when the screen opens and stays ready on writes on',
        () async {
          final status = FakeServerStatusRepository();
          final vm = LoginViewModel(
            sessionRepository: FakeSessionRepository(),
            serverStatusRepository: status,
          );
          addTearDown(vm.dispose);
          expect(vm.serverState, ServerCheckState.checking);
          await Future<void>.delayed(Duration.zero);
          expect(vm.serverState, ServerCheckState.ready);
          expect(status.checkCalls, 1);
        },
      );

      test('reports unreachable, and recovers on a new check', () async {
        final status = FakeServerStatusRepository()..setUnreachable();
        final vm = LoginViewModel(
          sessionRepository: FakeSessionRepository(),
          serverStatusRepository: status,
        );
        addTearDown(vm.dispose);
        await Future<void>.delayed(Duration.zero);
        expect(vm.serverState, ServerCheckState.unreachable);

        status.next = FakeServerStatusRepository().next;
        await vm.checkServer();
        expect(vm.serverState, ServerCheckState.ready);
      });

      test('reports read-only when the server has writes off', () async {
        final status = FakeServerStatusRepository()..setReadOnly();
        final vm = LoginViewModel(
          sessionRepository: FakeSessionRepository(),
          serverStatusRepository: status,
        );
        addTearDown(vm.dispose);
        await Future<void>.delayed(Duration.zero);
        expect(vm.serverState, ServerCheckState.readOnly);
      });

      test('never disables the keypad', () async {
        final status = FakeServerStatusRepository()..setUnreachable();
        final vm = LoginViewModel(
          sessionRepository: FakeSessionRepository(),
          serverStatusRepository: status,
        );
        addTearDown(vm.dispose);
        await Future<void>.delayed(Duration.zero);
        expect(vm.isKeypadDisabled, isFalse);
      });
    });
  });
}

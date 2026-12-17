import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Runs `tool/check_tokens.sh`. The script is the single source of truth for
/// the rules, so these tests call it instead of re-implementing it in Dart.
Future<ProcessResult> _run({String? root, List<String> args = const []}) {
  return Process.run(
    'bash',
    ['tool/check_tokens.sh', ...args],
    environment: {if (root != null) 'ARSITA_TOKEN_ROOT': root},
  );
}

/// Makes a throw-away repository with one file under `lib/ui/` and returns
/// its root.
Directory _fixture(
  String fileName,
  String source, {
  String baseline = '',
  String allowlist = '',
}) {
  final root = Directory.systemTemp.createTempSync('token_guard_');
  addTearDown(() => root.deleteSync(recursive: true));
  Directory('${root.path}/tool').createSync(recursive: true);
  File('${root.path}/tool/token_baseline.txt').writeAsStringSync(baseline);
  File('${root.path}/tool/token_allowlist.txt').writeAsStringSync(allowlist);
  final file = File('${root.path}/lib/ui/$fileName')
    ..createSync(recursive: true)
    ..writeAsStringSync(source);
  expect(file.existsSync(), isTrue);
  return root;
}

void main() {
  final skip = Platform.isWindows ? 'needs bash and perl' : null;

  test('the repository passes the guard', () async {
    final result = await _run();
    expect(result.exitCode, 0, reason: '${result.stdout}${result.stderr}');
  }, skip: skip);

  group('planted violations fail the guard', () {
    const cases = {
      'Color(0x)': "final c = Color(0xFF112233);",
      'Color.fromARGB': 'final c = Color.fromARGB(255, 1, 2, 3);',
      'Colors.red': 'final c = Colors.red;',
      'fontSize': 'const s = TextStyle(fontSize: 12);',
      'BorderRadius.circular': 'final r = BorderRadius.circular(8);',
      'Duration': 'const d = Duration(milliseconds: 200);',
      'EdgeInsets.all': 'const p = EdgeInsets.all(8);',
      'EdgeInsets.symmetric second arg':
          'const p = EdgeInsets.symmetric(horizontal: AppSpacing.s8, vertical: 4);',
      'EdgeInsets.fromLTRB over lines':
          'const p = EdgeInsets.fromLTRB(\n  AppSpacing.s8,\n  12,\n  AppSpacing.s8,\n  AppSpacing.s8,\n);',
      'SizedBox width': 'const b = SizedBox(width: 10);',
      'inline text': "const t = Text('Simpan perubahan');",
      'inline capitalised word': 'const t = Text("Tutup");',
    };
    cases.forEach((name, source) {
      test(name, () async {
        final root = _fixture('bad/bad.dart', '$source\n');
        final result = await _run(root: root.path);
        expect(result.exitCode, 1, reason: '${result.stdout}');
        expect('${result.stderr}', contains('lib/ui/bad/bad.dart'));
      }, skip: skip);
    });
  });

  group('allowed code passes the guard', () {
    const cases = {
      'tokens':
          'const p = EdgeInsets.all(AppSpacing.s8);\n'
          'final r = BorderRadius.circular(AppRadii.r12);\n'
          'const s = AppText.title;\n',
      'transparent colour': 'final c = Colors.transparent;',
      'zero values':
          'const p = EdgeInsets.fromLTRB(AppSpacing.s8, 0, 0, 0);\n'
          'const b = SizedBox(width: 0);',
      'identifier-like strings':
          "const k = 'login_button';\nconst r = '/home';",
      'comments and imports':
          "import 'package:flutter/material.dart';\n// Color(0xFF000000) fontSize: 12 'Simpan data'\n",
      'AppColors is not Colors': 'final c = AppColors.white;',
    };
    cases.forEach((name, source) {
      test(name, () async {
        final root = _fixture('ok/ok.dart', '$source\n');
        final result = await _run(root: root.path);
        expect(result.exitCode, 0, reason: '${result.stderr}');
      }, skip: skip);
    });

    test('exempt folders and strings files are not scanned', () async {
      final root = _fixture(
        'core/themes/t.dart',
        'final c = Color(0xFF000000);\n',
      );
      File('${root.path}/lib/ui/core/strings/s.dart')
        ..createSync(recursive: true)
        ..writeAsStringSync("const a = 'Simpan data';\n");
      File('${root.path}/lib/ui/home/home_strings.dart')
        ..createSync(recursive: true)
        ..writeAsStringSync("const a = 'Selamat pagi';\n");
      final result = await _run(root: root.path);
      expect(result.exitCode, 0, reason: '${result.stderr}');
    }, skip: skip);
  });

  group('baseline', () {
    const source =
        'const a = Color(0xFF000000);\nconst b = Color(0xFF111111);\n';

    test('equal count passes, one more fails', () async {
      final ok = _fixture('f/f.dart', source, baseline: 'lib/ui/f/f.dart 2\n');
      expect((await _run(root: ok.path)).exitCode, 0);

      final worse = _fixture(
        'f/f.dart',
        '${source}const c = Color(0xFF222222);\n',
        baseline: 'lib/ui/f/f.dart 2\n',
      );
      expect((await _run(root: worse.path)).exitCode, 1);
    }, skip: skip);

    test('fewer than the baseline passes', () async {
      final root = _fixture(
        'f/f.dart',
        'const a = Color(0xFF000000);\n',
        baseline: 'lib/ui/f/f.dart 2\n',
      );
      expect((await _run(root: root.path)).exitCode, 0);
    }, skip: skip);

    test('a file missing from the baseline must have zero', () async {
      final root = _fixture(
        'new/new.dart',
        source,
        baseline: 'lib/ui/other/other.dart 5\n',
      );
      expect((await _run(root: root.path)).exitCode, 1);
    }, skip: skip);
  });

  group('allowlist', () {
    test('skips a listed file that has a reason', () async {
      final root = _fixture(
        'data/quotes.dart',
        "const q = 'Selamat bekerja';\n",
        allowlist: 'lib/ui/data/quotes.dart | content copied from the web\n',
      );
      expect((await _run(root: root.path)).exitCode, 0);
    }, skip: skip);

    test('rejects an entry without a reason', () async {
      final root = _fixture(
        'data/quotes.dart',
        'const q = 1;\n',
        allowlist: 'lib/ui/data/quotes.dart\n',
      );
      final result = await _run(root: root.path);
      expect(result.exitCode, 1);
      expect('${result.stderr}', contains('no reason'));
    }, skip: skip);

    test('rejects an entry with an empty reason', () async {
      final root = _fixture(
        'data/quotes.dart',
        'const q = 1;\n',
        allowlist: 'lib/ui/data/quotes.dart |   \n',
      );
      expect((await _run(root: root.path)).exitCode, 1);
    }, skip: skip);
  });
}

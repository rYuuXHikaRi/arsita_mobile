import 'package:arsita_mobile/ui/core/themes/app_colors.dart';
import 'package:arsita_mobile/ui/core/widgets/async_state_body.dart';
import 'package:arsita_mobile/ui/core/widgets/empty_view.dart';
import 'package:arsita_mobile/ui/core/widgets/error_view.dart';
import 'package:arsita_mobile/ui/core/widgets/info_tile.dart';
import 'package:arsita_mobile/ui/core/widgets/labeled_value_row.dart';
import 'package:arsita_mobile/ui/core/widgets/legend_row.dart';
import 'package:arsita_mobile/ui/core/widgets/loading_view.dart';
import 'package:arsita_mobile/ui/core/widgets/status_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'kit_test_helpers.dart';

Color? _badgeColor(WidgetTester tester) {
  final box = tester.widget<Container>(
    find.descendant(
      of: find.byType(StatusBadge),
      matching: find.byType(Container),
    ),
  );
  return (box.decoration as BoxDecoration).color;
}

void main() {
  group('StatusBadge', () {
    testWidgets('attendance kinds show their label and colours', (
      tester,
    ) async {
      const expected = {
        AttendanceBadgeKind.complete: AppColors.statusCompleteBg,
        AttendanceBadgeKind.late: AppColors.statusLateBg,
        AttendanceBadgeKind.incomplete: AppColors.statusIncompleteBg,
        AttendanceBadgeKind.empty: AppColors.statusEmptyBg,
      };
      for (final entry in expected.entries) {
        await pumpKit(
          tester,
          StatusBadge.attendance(entry.key, label: 'Status ${entry.key.name}'),
        );
        expect(find.text('Status ${entry.key.name}'), findsOneWidget);
        expect(_badgeColor(tester), entry.value, reason: '${entry.key}');
      }
    });

    testWidgets('leave kinds show their label and colours', (tester) async {
      const expected = {
        LeaveBadgeKind.pending: AppColors.chipPendingBg,
        LeaveBadgeKind.approved: AppColors.chipApprovedBg,
        LeaveBadgeKind.rejected: AppColors.chipRejectedBg,
        LeaveBadgeKind.cancelled: AppColors.softFill,
      };
      for (final entry in expected.entries) {
        await pumpKit(
          tester,
          StatusBadge.leave(entry.key, label: entry.key.name),
        );
        expect(_badgeColor(tester), entry.value, reason: '${entry.key}');
      }
    });

    testWidgets('label is read by screen readers', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpKit(
        tester,
        StatusBadge.leave(LeaveBadgeKind.pending, label: 'Menunggu'),
      );
      expect(find.bySemanticsLabel('Menunggu'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('a long label wraps on a small screen', (tester) async {
      await pumpKitSmall(
        tester,
        StatusBadge.attendance(
          AttendanceBadgeKind.late,
          label: 'Belum Lengkap + Telat dengan keterangan yang panjang sekali',
        ),
      );
    });
  });

  group('LabeledValueRow', () {
    testWidgets('shows label and value and reads them as one', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpKit(
        tester,
        const LabeledValueRow(label: 'Masuk', value: '07:24'),
      );
      expect(find.text('Masuk'), findsOneWidget);
      expect(find.text('07:24'), findsOneWidget);
      expect(find.bySemanticsLabel('Masuk, 07:24'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('top divider can be turned off', (tester) async {
      Border? border() {
        final box = tester.widget<Container>(
          find
              .descendant(
                of: find.byType(LabeledValueRow),
                matching: find.byType(Container),
              )
              .first,
        );
        return (box.decoration as BoxDecoration).border as Border?;
      }

      await pumpKit(
        tester,
        const LabeledValueRow(label: 'Masuk', value: '07:24'),
      );
      expect(border(), isNotNull);

      await pumpKit(
        tester,
        const LabeledValueRow(
          label: 'Masuk',
          value: '07:24',
          showTopDivider: false,
        ),
      );
      expect(border(), isNull);
    });

    testWidgets('accepts a widget as value', (tester) async {
      await pumpKit(
        tester,
        LabeledValueRow(
          label: 'Status',
          valueWidget: StatusBadge.leave(
            LeaveBadgeKind.approved,
            label: 'Disetujui',
          ),
        ),
      );
      expect(find.text('Disetujui'), findsOneWidget);
    });

    testWidgets('a long value wraps on a small screen', (tester) async {
      await pumpKitSmall(
        tester,
        const LabeledValueRow(
          label: 'Alasan',
          value:
              'Keperluan keluarga yang mendesak dan memerlukan waktu cukup lama',
        ),
      );
    });
  });

  group('InfoTile', () {
    Widget tile() => const InfoTile(
      label: 'Jam Masuk',
      value: '07:24',
      icon: Icon(Icons.login),
      iconColor: AppColors.successStart,
      iconBackground: AppColors.masukTileBg,
    );

    testWidgets('shows caption and value, read as one node', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpKit(tester, tile());
      expect(find.text('Jam Masuk'), findsOneWidget);
      expect(find.text('07:24'), findsOneWidget);
      expect(find.bySemanticsLabel('Jam Masuk, 07:24'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('applies the icon colour through the icon theme', (
      tester,
    ) async {
      await pumpKit(tester, tile());
      final icon = tester.widget<Icon>(find.byIcon(Icons.login));
      final theme = IconTheme.of(tester.element(find.byIcon(Icons.login)));
      expect(icon.color, isNull);
      expect(theme.color, AppColors.successStart);
    });

    testWidgets('two tiles side by side fit 320x568 at text scale 1.3', (
      tester,
    ) async {
      await pumpKitSmall(
        tester,
        Row(
          children: [
            Expanded(child: tile()),
            const SizedBox(width: 8),
            const Expanded(
              child: InfoTile(
                label: 'Jam Pulang',
                value: 'Belum presensi',
                icon: Icon(Icons.logout),
                iconColor: AppColors.incompleteStart,
                iconBackground: AppColors.pulangTileBg,
              ),
            ),
          ],
        ),
      );
    });
  });

  group('LegendRow', () {
    const items = [
      LegendItem(label: 'Lengkap', gradient: AppColors.successGradient),
      LegendItem(label: 'Telat masuk', color: AppColors.lateStart),
      LegendItem(label: 'Belum absen pulang', color: AppColors.incompleteStart),
      LegendItem(
        label: 'Tidak ada absen',
        color: AppColors.softFillAlt,
        borderColor: AppColors.legendEmptyBorder,
      ),
    ];

    testWidgets('lays four items out in two columns', (tester) async {
      await pumpKit(tester, const LegendRow(items: items));
      final first = tester.getTopLeft(find.text('Lengkap'));
      final second = tester.getTopLeft(find.text('Telat masuk'));
      final third = tester.getTopLeft(find.text('Belum absen pulang'));
      expect(second.dy, first.dy);
      expect(second.dx, greaterThan(first.dx));
      expect(third.dy, greaterThan(first.dy));
      expect(third.dx, first.dx);
    });

    testWidgets('an odd count leaves the last cell empty', (tester) async {
      await pumpKit(tester, LegendRow(items: items.take(3).toList()));
      expect(find.text('Belum absen pulang'), findsOneWidget);
    });

    testWidgets('each chip is one semantic node with its label', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpKit(tester, const LegendRow(items: items));
      expect(find.bySemanticsLabel('Telat masuk'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('chips grow instead of overflowing on a small screen', (
      tester,
    ) async {
      await pumpKitSmall(tester, const LegendRow(items: items));
    });

    testWidgets('text is at least 11 sp', (tester) async {
      await pumpKit(tester, const LegendRow(items: items));
      final text = tester.widget<Text>(find.text('Lengkap'));
      expect(text.style!.fontSize, greaterThanOrEqualTo(11));
    });
  });

  group('AsyncStateBody', () {
    const content = Text('ISI');

    testWidgets('shows the child when nothing is wrong', (tester) async {
      await pumpKit(tester, const AsyncStateBody(child: content));
      expect(find.text('ISI'), findsOneWidget);
    });

    testWidgets('loading wins over error and empty', (tester) async {
      await pumpKit(
        tester,
        const AsyncStateBody(
          isLoading: true,
          errorMessage: 'gagal',
          isEmpty: true,
          child: content,
        ),
      );
      expect(find.byType(LoadingView), findsOneWidget);
      expect(find.byType(ErrorView), findsNothing);
    });

    testWidgets('error wins over empty and retries', (tester) async {
      var retried = 0;
      await pumpKit(
        tester,
        AsyncStateBody(
          errorMessage: 'Gagal memuat',
          isEmpty: true,
          onRetry: () => retried++,
          child: content,
        ),
      );
      expect(find.text('Gagal memuat'), findsOneWidget);
      await tester.tap(find.text('Coba lagi'));
      expect(retried, 1);
    });

    testWidgets('empty shows the empty message', (tester) async {
      await pumpKit(
        tester,
        const AsyncStateBody(
          isEmpty: true,
          emptyMessage: 'Tidak ada pengajuan.',
          child: content,
        ),
      );
      expect(find.byType(EmptyView), findsOneWidget);
      expect(find.text('Tidak ada pengajuan.'), findsOneWidget);
    });

    testWidgets('an empty error string is not an error', (tester) async {
      await pumpKit(
        tester,
        const AsyncStateBody(errorMessage: '', child: content),
      );
      expect(find.text('ISI'), findsOneWidget);
    });

    testWidgets('every state fits a small screen', (tester) async {
      for (final body in const [
        AsyncStateBody(isLoading: true, child: content),
        AsyncStateBody(errorMessage: 'Gagal', child: content),
        AsyncStateBody(isEmpty: true, child: content),
      ]) {
        await pumpKitSmall(tester, body);
      }
    });
  });
}

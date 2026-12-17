# Component registry

Owned by F0. Tracks read it before building any widget. Update the row when a component is created or
changed. "Used by" lists screens, so a change request can see its impact.

Status: `exists` (before the reboot), `done` (built, tested; frozen at `kit-v1` once the human merges and
tags it). A track never edits a `done` row's file: it files a change request instead.

Every widget below has a doc comment with a usage example in its own file, and a widget test plus a 320x568 at
text scale 1.3 test in `test/ui/core/`. Web sources are cited in code comments as `web <file>:<lines>`.
Parameters listed are the ones a screen sets; the rest have defaults.

## Tokens and strings

| Component | File | Status | What it holds | Used by |
| --- | --- | --- | --- | --- |
| AppColors | `lib/ui/core/themes/app_colors.dart` | done | every colour, each with a web source or an `UNSOURCED(kept)` / `APP-ONLY(kept)` mark | all |
| AppText | `lib/ui/core/themes/app_text.dart` | done | named text styles (`title`, `heading`, `body`, `label`, `caption`, `button`, `number`, `calendarDay(weekRows)`, ...); none under 11 sp | all |
| AppSpacing, AppRadii | `lib/ui/core/themes/` | done | `s2`..`s24`, `r3`..`r24`, `pill` | all |
| AppSizes | `lib/ui/core/themes/app_sizes.dart` | done | `minTouchTarget` 48, header and nav heights, calendar cell minimums, dialog widths, PIN key sizes | all |
| AppMotion | `lib/ui/core/themes/app_motion.dart` | done | durations, curve, `AppMotion.of(context, d)` which returns zero when the phone turned animations off | all |
| ArsitaTheme (ThemeExtension) | `lib/ui/core/themes/app_theme.dart` | done | gradients, radii, shadows, `plainDialogShadow`; read with `Theme.of(context).extension<ArsitaTheme>()` | all |
| AppStrings | `lib/ui/core/strings/app_strings.dart` | done | shared words (`close`, `cancel`, `retry`, ...), `monthNames`, `weekdayShort`, `fullDate()`, `monthYear()`, `pinDigits()`, period picker titles | all |
| ErrorMessages | `lib/ui/core/strings/error_messages.dart` | done | `forCode(code, retryAfterSeconds:)`, `forException(ApiException)`; all 24 contract codes and 4 `CLIENT_*` codes. **Wording needs human review** | all |
| LeaveTypes | `lib/ui/core/strings/leave_types.dart` | done | the seven API type names and their codes (CT, CM, CS, CI, CH, CU, DL, CK) | leave, records |

Screen text of a feature goes in that feature's own `*_strings.dart` (the guard exempts those files).

## Widgets

| Component | File | Status | Parameters worth knowing | Used by |
| --- | --- | --- | --- | --- |
| ArsitaButton | `widgets/arsita_button.dart` | done | `label`, `onPressed`, `variant` (primary, dismiss, dismissSoft, destructive, success), `isLoading`, `icon`, `fullWidth`, `height`, `flatColor`, `gradient`, `foregroundColor`, `borderRadius` | all |
| ArsitaCard | `widgets/arsita_card.dart` | done | `child`, `padding`, `gradient`, `backgroundColor`, `borderColor`, `radius`, `shadows` | home, records, leave, account |
| ArsitaDialog | `widgets/arsita_dialog.dart` | done | `title`, `subtitle`, `body`, `footer` (pinned below the scroll area), `onClose`, `style` (`headered` brown header, `plain` card), `fullScreen`, `maxWidth`, `closeLabel`. Names itself for screen readers | account, placeholders; every popup |
| ArsitaOverlayPage | `widgets/arsita_overlay_page.dart` | done | `ArsitaOverlayPage.build(key: state.pageKey, child: ..., barrierColor:)` (default `AppColors.scrim`; Akun passes `accountScrim`): a popup is a route, so the integrity gate redirect covers it | feature route files |
| ArsitaConfirmDialog | `widgets/arsita_confirm_dialog.dart` | done | `title`, `message`, `confirmLabel`, `cancelLabel`, `icon`, `destructive`, `cancelAboveConfirm` | account |
| ArsitaSelectField | `widgets/arsita_select_field.dart` | done | `label`, `value`, `items`, `onChanged`, `hint`; style overrides `borderColor`, `fillColor`, `labelStyle`, `valueStyle` | leave, payslip, period picker |
| ArsitaTextField | `widgets/arsita_text_field.dart` | done | `label`, `controller`, `hint`, `errorText`, `keyboardType`, `minLines`, `maxLines`, `maxLength`, `obscureText`, `onChanged`; 48 dp minimum, focus ring | leave, account |
| ArsitaDateField | `widgets/arsita_date_field.dart` | done | `label`, `value`, `firstDate`, `lastDate`, `onChanged`, `hint`, `errorText`; shows `dd/MM/yyyy`, opens the Material date picker | leave |
| ArsitaToast | `widgets/arsita_toast.dart` | done | `showArsitaToast(context, message:, kind:)` with `ArsitaToastKind` success, error, info | login, home, all |
| DemoBanner | `widgets/demo_banner.dart` | done | none | app |
| EmptyView / ErrorView / LoadingView | `widgets/` | done | `message`, `icon`, `action` / `message`, `onRetry`, `retryLabel` / `message` | home, login, records, leave |
| AsyncStateBody | `widgets/async_state_body.dart` | done | `child`, `isLoading`, `errorMessage`, `isEmpty`, `emptyMessage`, `onRetry`. Loading wins over error, error over empty | records, leave, account |
| StatusBadge | `widgets/status_badge.dart` | done | `StatusBadge.attendance(AttendanceBadgeKind, label:)` (complete, late, incomplete, empty) and `StatusBadge.leave(LeaveBadgeKind, label:)` (pending, approved, rejected, cancelled) | records, leave |
| LabeledValueRow | `widgets/labeled_value_row.dart` | done | `label`, `value` or `valueWidget`, `showTopDivider`; reads as one node | records, leave, account |
| InfoTile | `widgets/info_tile.dart` | done | `label`, `value`, `icon` (any widget), `iconColor`, `iconBackground`; extracted from `_TimeTile` in `home_screen.dart` | home, records |
| LegendRow, LegendItem | `widgets/legend_row.dart` | done | `items: [LegendItem(label:, color: or gradient:, borderColor:)]`; two columns, grows with text scale | records, jadwal |
| MonthCalendarGrid<T> | `widgets/month_calendar_grid.dart` | done | `year`, `month`, `dataFor(date)`, `cellBuilder(context, date, data)`, `onDayTap`, `isDayTappable`, `semanticLabelFor`; Sunday first; `leadingBlanks()` and `weekRows()` are static. Draws no cell look | riwayat, jadwal |
| CalendarMonthBar | `widgets/calendar_month_bar.dart` | done | `year`, `month`, `onPrevious`, `onNext`, `onPickPeriod`; 48 dp buttons | riwayat, jadwal |
| PeriodPickerDialog | `widgets/period_picker_dialog.dart` | done | `PeriodPickerDialog.show(context, title:, initialMonth:, initialYear:)` returns `({int month, int year})?`; `yearOptions()` follows the web | riwayat, jadwal, slip gaji |
| LeaveTypeStyle | `widgets/leave_type_style.dart` | done | `LeaveTypeStyle.of(type, surface: LeaveSurface.riwayat or jadwal)` gives `code`, `gradient`, `textColor`, `isFallback`. Unknown type falls back to `leaveOther` / `CK`. **The two surfaces differ for Haji, Umroh, Dinas Luar and other** (web has two palettes) | riwayat, jadwal, leave |
| PinKeypad, PinDots | `widgets/pin_keypad.dart` | done | `PinKeypad(onDigit:, onBackspace:, onClear:, disabled:, onFeedback:)`; `PinDots(length:, filled:)`. Extracted from `login_screen.dart` | login, payslip |

## Feature widgets that are not in the kit

| Component | File | Why not kit | Used by |
| --- | --- | --- | --- |
| AccountDialogShell | `lib/ui/account/widgets/account_dialog_shell.dart` | The web styles the Akun dialogs apart from the Beranda popups (`css/account.css`); used by Akun menu and Edit Profil only | account |
| AccountActionTile | `lib/ui/account/widgets/account_action_tile.dart` | One menu, one look | account |

## Routing and wiring helpers (not widgets)

| Component | File | Status | Notes | Used by |
| --- | --- | --- | --- | --- |
| RouteViewModelHost<T> | `lib/routing/route_helpers.dart` | done | `create`, `builder`; builds a view model once per route and keeps it across router rebuilds | feature route files |
| Feature route files | `lib/routing/feature_routes/*.dart` | done | one per track; see `feature_routes/README.md` | each track |
| Feature provider files | `lib/config/feature_providers/*.dart` | done | `...ProvidersDevelopment()` and `...ProvidersRemote()` per track | each track |

## Shared data (read-only for tracks)

| Component | File | Status | Notes | Used by |
| --- | --- | --- | --- | --- |
| LeaveRepository | `lib/data/repositories/leave/` | done | `types()`, `list()`, `submit()`, `cancel(id)`; `RemoteLeaveRepository`, `DemoLeaveRepository` (`lib/config/`), `FakeLeaveRepository` (`testing/fakes/`) | leave, records |
| AttendanceRepository additions | `lib/data/repositories/attendance/` | done | `monthHistory(year:, month:)` reads every page; `summary(from:, to:)` | records, home |
| ProfileRepository | `lib/data/repositories/profile/` | exists, unchanged | already has name, NIP, division, active and device id | account, home |
| DomainFixtures | `testing/fixtures/domain_fixtures.dart` | done | invented leave requests, one December month of scans and its summary | all tests |
| Holiday data | `assets/data/holidays-id.json` | done | unchanged copy of the web file; a `HolidayRepository` is the Riwayat and Jadwal track's job (D2) | records |

## Private widgets that look reusable (candidates, F0 decides during its audit)

`_NoticeBanner`, `_StatusCard`, `_AttendanceTilesBox`, `_DailyQuoteCard`, `_HomeScanButton` in
`home_screen.dart`; `_LoginErrorCard` in `login_screen.dart`; `_AccountActionTile` in `account_overlay.dart`;
`_ShellHeader`, `_ShellBottomNav` in `arsita_shell.dart`. Keep a widget private only if exactly one screen
uses it and it is already composed from kit parts.

## kit-v1.1 additions (2026-12-17)

Tokens from CR-T1-1, CR-T2-1, CR-T2-2, CR-T5-1 (see `change-requests.md`, NOTICE-1) and one widget option:
`MonthCalendarGrid.leadingBlankBuilder` (CR-T2-3). `StatusBadge.attendance(incomplete)` is now blue.

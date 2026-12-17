# Component registry

Owned by F0. Tracks read it before building any widget. Update the row when a component is created or
changed. "Used by" lists screens, so a change request can see its impact.

Status: `exists` (before the reboot), `todo` (F0 will build), `done` (built, tested, frozen at `kit-v1`).

| Component | File | Status | Parameters worth knowing | Used by |
| --- | --- | --- | --- | --- |
| ArsitaButton | `lib/ui/core/widgets/arsita_button.dart` | exists | `variant`, `isLoading`, `icon`, `fullWidth`, `height` | all |
| ArsitaCard | `lib/ui/core/widgets/arsita_card.dart` | exists | | home, records, leave, account |
| ArsitaDialog | `lib/ui/core/widgets/arsita_dialog.dart` | exists, to extend | `title`, `subtitle`, `body`, `footer`, `onClose`, `maxWidth` | account, placeholders |
| ArsitaConfirmDialog | `lib/ui/core/widgets/arsita_confirm_dialog.dart` | exists | | account |
| ArsitaSelectField | `lib/ui/core/widgets/arsita_select_field.dart` | exists | | (leave, payslip planned) |
| ArsitaToast | `lib/ui/core/widgets/arsita_toast.dart` | exists | | login, home |
| DemoBanner | `lib/ui/core/widgets/demo_banner.dart` | exists | | app |
| EmptyView / ErrorView / LoadingView | `lib/ui/core/widgets/` | exists | | home, login |
| ArsitaTheme (ThemeExtension) | `lib/ui/core/themes/app_theme.dart` | exists, to extend | gradients, radii, shadows | all |
| AppColors | `lib/ui/core/themes/app_colors.dart` | exists | | all |
| AppText | `lib/ui/core/themes/app_text.dart` | todo | | all |
| AppSpacing, AppRadii, AppSizes, AppMotion | `lib/ui/core/themes/` | todo | | all |
| AppStrings, ErrorMessages | `lib/ui/core/strings/` | todo | | all |
| ArsitaTextField | `lib/ui/core/widgets/arsita_text_field.dart` | todo | | leave, account |
| ArsitaDateField | `lib/ui/core/widgets/arsita_date_field.dart` | todo | | leave |
| MonthCalendarGrid<T> | `lib/ui/core/widgets/month_calendar_grid.dart` | todo | | riwayat, jadwal |
| CalendarMonthBar | `lib/ui/core/widgets/calendar_month_bar.dart` | todo | | riwayat, jadwal |
| PeriodPickerDialog | `lib/ui/core/widgets/period_picker_dialog.dart` | todo | | riwayat, jadwal, slip gaji |
| StatusBadge | `lib/ui/core/widgets/status_badge.dart` | todo | | riwayat, leave |
| LabeledValueRow | `lib/ui/core/widgets/labeled_value_row.dart` | todo | | riwayat, leave, account |
| InfoTile | `lib/ui/core/widgets/info_tile.dart` | todo (extract `_TimeTile` from `home_screen.dart`) | | home, riwayat |
| LegendRow | `lib/ui/core/widgets/legend_row.dart` | todo | | riwayat, jadwal |
| PinKeypad, PinDots | `lib/ui/core/widgets/pin_keypad.dart` | todo (extract `_PinKeypad`, `_PinDotsField` from `login_screen.dart`) | | login, payslip |
| LeaveTypeStyle | `lib/ui/core/widgets/leave_type_style.dart` | todo | type name to gradient and short code, fallback `leaveOther` | riwayat, jadwal, leave |
| AsyncStateBody | `lib/ui/core/widgets/async_state_body.dart` | todo | | riwayat, jadwal, leave, account |

## Private widgets that look reusable (candidates, F0 decides during its audit)

`_NoticeBanner`, `_StatusCard`, `_AttendanceTilesBox`, `_DailyQuoteCard`, `_HomeScanButton` in
`home_screen.dart`; `_LoginErrorCard` in `login_screen.dart`; `_AccountActionTile` in `account_overlay.dart`;
`_ShellHeader`, `_ShellBottomNav` in `arsita_shell.dart`. Keep a widget private only if exactly one screen
uses it and it is already composed from kit parts.

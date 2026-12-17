# T3: Pengajuan (leave and manual attendance)

Branch `track/t3-leave` from `kit-v1`. Worktree `~/arsita-wt/t3`.

## Goal

Replace the Pengajuan placeholder with the web's flow: chooser, leave form, history, detail, cancel, and the
manual-attendance information dialog.

## Sources

- `02-audit/_web-behaviour/` for pengajuan; `.agents/Design/06-pengajuan/*`
- `scan.html`: manual popup HTML 8448–8465, leave form 8466–8550, detail 8733–8758; JS 11198–11400
  (`loadCutiHistory`, `openCutiDetailFromRow`), type labels and colours 11568–11600; chooser: grep
  `navPengajuan` (it is built in JS)
- `.agents/plan/05b-leave.md` (tasks and error rules)
- API: `GET /v1/leave/types`, `GET /v1/leave`, `POST /v1/leave`, `POST /v1/leave/{id}/cancel`, and the error
  table (`LEAVE_OVERLAP`, `LEAVE_NOT_PENDING`, `INVALID_INPUT`, `SESSION_EXPIRED`, 503 family)

## Owns / must not touch

Owns: section T3 in `05-registry/ownership.md`. Uses the `LeaveRepository` built by F0 (read only). If it
lacks something the form needs, file a change request.

## Kit parts to use

`ArsitaDialog` for every popup (chooser, form, history, detail, manual info), `ArsitaConfirmDialog` (cancel),
`ArsitaSelectField` (type), `ArsitaDateField`, `ArsitaTextField` (reason), `StatusBadge`, `LabeledValueRow`,
`LeaveTypeStyle`, `ArsitaCard` or a list card made from it, `AsyncStateBody`, `ArsitaButton`, `ArsitaToast`.

## Tasks

- [ ] T3.1 Fill `02-audit/pengajuan.md`.
- [ ] T3.2 Chooser: "Cuti / Izin", "Manual", "Batal" exactly as the web (labels from the web's code).
- [ ] T3.3 Manual attendance: information dialog only (web 8448–8465), no request is sent.
- [ ] T3.4 Form: types from the server (never a typed list), start and end date (past allowed, end not before
      start), reason; "Ajukan" is the primary button and "Lihat Riwayat Pengajuan" secondary. Validation
      messages from the strings file. Disable buttons while sending.
- [ ] T3.5 Submit safety: one submit per tap; **never resubmit automatically**. After a timeout reload the
      list and tell the user to check before trying again. `LEAVE_OVERLAP` keeps the form filled;
      `LEAVE_NOT_PENDING` reloads the list. Error text only through `ErrorMessages` from the kit.
- [ ] T3.6 History: year filter, cards with `StatusBadge` for `Menunggu`, `Disetujui`, `Ditolak`, `Dibatalkan`,
      empty and error states.
- [ ] T3.7 Detail: type, dates, status, reason, rejection reason; "Batalkan Pengajuan" only for `Menunggu`,
      with confirmation.
- [ ] T3.8 Wiring in `leave_routes.dart` and `leave_providers.dart` (remote and demo with a fake that never
      leaves memory).
- [ ] T3.9 Tests: validation, each error code, double tap submits once, cancel flow, long reason text, empty
      and error, small screen with the keyboard open (320x568, text scale 1.3).
- [ ] T3.10 Migrate your folders to tokens and strings; `06-reports/T3-report.md`.

## Out of scope

Editing a submitted request, attachments (the API has none), push notifications.

## Accept

Analyze and tests green. Human: submit, see it, cancel it on the test server (G3).

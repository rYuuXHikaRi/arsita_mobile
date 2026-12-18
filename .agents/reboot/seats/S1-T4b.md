# Seat S1, second round: T4 follow-up (Foto Profil picker, SIMRS data layer)

Worktree `~/arsita-wt/s1`, branch `track/t4-followup` (started from the merged `main`). Read
`.agents/reboot/seats/COMMON.md` first, then follow it. Your track file is `04-tracks/T4-account-payslip.md`;
tasks T4.3 to T4.9 are merged. This round only closes what the human saw on the phone and what the main session
unblocked:

1. **Foto Profil picker.** "Pemilih foto belum tersedia pada build ini" is shown because no `PhotoBytesPicker` is
   wired. `image_picker: 1.2.1` is now in `pubspec.yaml` (CR-T4-4, done). Wire a real picker behind the existing
   `PhotoBytesPicker` hook in `lib/ui/account/`, behaviour from `js/account.js` (cite lines). The upload must be a
   JPEG of at most 200 KB and at most 4096 px per side (`api-contract.md`, `POST /v1/profile/photo`); compress with
   `image_picker`'s own options only, no new package. Demo mode keeps its fake. Default avatar stays the themed
   person icon (human decision). If the picker needs an Android permission or an `AndroidManifest.xml` change, stop
   and write a change request: you do not own `android/`.
2. **SIMRS data layer (CR-T4-5, lease in `ownership.md`).** Move the Akses SIMRS service you kept inside
   `lib/ui/account/simrs/` to the leased paths (`lib/data/repositories/simrs/**`, `simrs_dto.dart`,
   `lib/domain/models/simrs_access.dart`, its fake and tests), abstract repository, remote and demo, as the other
   repositories. Behaviour does not change. Skip this if it would make the diff larger than the value; say so.
3. Tests for both, `tool/check_tokens.sh`, `tool/flutterw analyze`, tests for your folders. Update `T4-report.md`
   (what changed, what you could not check, "not tested on a real Android 5 phone").

The real picker cannot be seen in demo mode on an emulator without a gallery image: say in the report how the human
should test it. Stop when done.

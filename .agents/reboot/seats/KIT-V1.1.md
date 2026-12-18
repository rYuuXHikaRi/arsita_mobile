# Follow-up for every seat: swap stand-ins for the kit-v1.1 tokens

Read `.agents/reboot/seats/COMMON.md` and NOTICE-1 in `05-registry/change-requests.md` first. This is a small task
after your track report; it is not a new track. The human has already committed your work as `wip` and rebased your
branch onto `main` (which contains kit-v1.1).

1. Find every stand-in: `rg "TODO\(kit-request" lib test` in your own folders.
2. Replace each one with the new token below, delete the TODO comment, and delete any value you copied by hand.
   If a token does not fit, do not invent one: write a change request and leave the TODO.
3. Run `tool/flutterw analyze`, then the tests for your folders. Compare with the web where the value changed.
4. Set your CR blocks to `Status: done (kit-v1.1)`, update your report (what changed, what you could not check),
   update your STATUS block, and stop. Do not commit.

Mapping:

- **S4, T5** (CR-T5-1): `ArsitaTheme.headerShadow`, `bottomNavShadow`, `AppColors.headerAvatarBg`,
  `headerMetaBg`, `AppSizes.headerAvatarIcon`, `loginScrim`, `loginCardBg`, `loginCardBorder`, `loginLogo`,
  `loginCardMaxWidth`, `loginLoader`, `AppRadii.r30`, `AppSpacing.s22`, `AppText.loginBadge`, `loginPrompt`.
- **S2, T2** (CR-T2-1, CR-T2-2, CR-T2-3): `holiday*`, `sitanala*`, `calendarGrayBorder`, `statusLeavePending*`,
  `statusLeaveCancelled*`, and `MonthCalendarGrid.leadingBlankBuilder` for the dashed gray cells. The incomplete
  badge is now blue in the kit: remove your local override.
- **S3, T1** (CR-T1-1): `AppMotion.scanCompleteHide`, `scanSuccessClose`, `scanErrorClose`, `scanLaserSweep`,
  `scanOpenTransition`, `scanFeedbackPulse`, and `AppColors.statusSuccessStart` for the success card gradient start.
- **S1, T4**: no stand-ins. Re-run analyze and your tests after the rebase and report anything that broke.

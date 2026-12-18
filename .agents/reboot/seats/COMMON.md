# Seat rules (every seat reads this first)

You are one of four sessions working at the same time on the ARSITA Mobile reboot. The main session is the
gatekeeper. Your seat file tells you your track.

## Read first, in this order

1. `.agents/reboot/00-README.md` (hard rules, decisions D1 to D9)
2. `.agents/reboot/00-four-session-protocol.md`
3. your track file, `05-registry/ownership.md` (your section only), `05-registry/components.md`,
   `03-kit/README.md`, `02-audit/README.md`, and the sources your track file lists
4. the newest `NOTICE` block in `05-registry/change-requests.md`

## Resuming

If `06-reports/<track>-checkpoint.md` exists, you are resuming: read it before everything in step 3, check its
"In progress" files against the code, then continue from "Next". Do not redo ticked tasks.

## Rules

- Edit only paths in your track's Owns list. Never edit the kit (`lib/ui/core/**`), `pubspec.yaml`, `tool/*`,
  the contract docs (`.agents/docs/api-*.md`), `router.dart`, `dependencies.dart` or another seat's files. If you
  need a change there, append a block to `05-registry/change-requests.md` and take the next task that is not blocked.
- Reuse kit components. No hardcoded colours, sizes, radii, durations or user-facing text. No invented endpoints,
  fields, copy or colours. Every UI element traces to a `scan.html` line range in your report's evidence list.
- Start with your `02-audit` files and show the human the gap-list summary. Then show the task list and **wait for
  approval** before editing code. (When resuming, skip this.)
- At the start and end of every task, edit only your own block in `06-reports/STATUS.md`. Set `heavy run: yes`
  before a whole-project analyze or the full test run and `no` afterwards. If two other seats already show yes,
  do other work first.
- Reread the newest NOTICE in `change-requests.md` at the start of each task.
- Never run `tool/verify.sh`, never build an APK, never commit, never kill a process you did not start.
- When the human says "checkpoint": finish or park the task, write `06-reports/<track>-checkpoint.md` from
  `06-reports/checkpoint-template.md`, then stop.
- Stop and report (do not improvise) when a source is missing or contradicts another, a task needs a file outside
  your Owns list, a package seems necessary, or anything touches secrets, server addresses, PINs or employee data.
- When your track is done, write `06-reports/<track>-report.md` and stop.

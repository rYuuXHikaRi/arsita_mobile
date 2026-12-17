# Four-session protocol

This replaces the "five worktrees" setup in `00-parallel-protocol.md`. Everything else there (ownership,
change requests, stop conditions, gates) still applies. Decided by the human on 2026-12-17.

## Who is who

| Seat | Job | Branch | Worktree |
| --- | --- | --- | --- |
| Main (gatekeeper) | Reviews reports, merges, tags, owns the kit, `pubspec.yaml` and the contract docs, answers change requests, runs INT. Writes no feature code before INT. | `main`, later `track/int` | the repository folder |
| S1 | T4 Akun and Slip Gaji (resumed fresh from the closed F0/T4 session) | `track/t4-account` | `~/arsita-wt/s1` |
| S2 | T2 Riwayat and Jadwal, alone | `track/t2-records` | `~/arsita-wt/s2` |
| S3 | T1 Home and scan, alone | `track/t1-home-scan` | `~/arsita-wt/s3` |
| S4 | T5 Login and shell first, then T3 Pengajuan | `track/t5-login-shell`, then `track/t3-leave` | `~/arsita-wt/s4` |

A session never changes seat and never takes another seat's files. Only four sessions exist. A queue (S4) moves
to its next track only after the first track is merged (see "Moving S4 to T3").

## Start-up (human, once, after you allow the F0 commit)

The human stages by name, and nothing is committed before the human says so. Order:

1. In the repository folder, commit the F0 files by name on `track/f0-foundation`. Leave the T4 files
   (`lib/ui/account/**`, `test/ui/account/**`, `02-audit/akun.md`, the T4 handoff report, the T4 track file)
   and the unexplained Design deletions out of this commit.
2. Run `tool/verify.sh`. When it passes, `git tag kit-v1`.
3. `git switch -c track/t4-account`, stage the T4 files by name, commit as `wip: T4.2 menu from closed session`.
4. `git switch main` and `git merge --ff-only track/f0-foundation`.
5. Create the worktrees on the home partition:

       mkdir -p ~/arsita-wt
       git worktree add ~/arsita-wt/s1 track/t4-account
       git worktree add ~/arsita-wt/s2 -b track/t2-records     kit-v1
       git worktree add ~/arsita-wt/s3 -b track/t1-home-scan   kit-v1
       git worktree add ~/arsita-wt/s4 -b track/t5-login-shell kit-v1
       for s in s1 s2 s3 s4; do cp env/dev.json ~/arsita-wt/$s/env/dev.json 2>/dev/null; done
       # in each worktree: tool/flutterw pub get

`env/dev.json` is ignored by git, copied by hand, and never committed. If the human prefers another order,
the rule is: kit files committed and tagged first, T4's files on their own branch.

## Prompts

The prompt for each seat is in `07-agent-prompts.md`, section "Four-session prompts".

## Status board

`06-reports/STATUS.md` has one block per seat. Each session edits **only its own block** at the start and end
of every task. The main session reads it to see everything in one place. Before a heavy run
(`tool/flutterw analyze` of the whole project or the full `tool/flutterw test`) a session sets `heavy run: yes` in
its block and sets it back afterwards. **At most two seats may show `heavy run: yes` at the same time.** If two
already do, wait and take a task that needs no heavy run. Agents never run `tool/verify.sh` or build an APK.

## Interrupting a session

Interruptions happen at a task boundary. Reasons: the human must run `tool/verify.sh`, the context is full,
the human wants to review, or something changed (for example the API).

1. The session finishes or parks its current task and writes `06-reports/<track>-checkpoint.md` from
   `06-reports/checkpoint-template.md`: done, in progress, next, files touched, open questions, blocked tasks.
2. The human commits everything in that worktree as `wip: <track> checkpoint` on that branch. No file is lost.
3. To resume, the human opens a fresh context in the same worktree and pastes the **resume prompt**. It reads the
   checkpoint first and continues from "next".

If the session cannot reach a task boundary (it is in a loop or off the rails), use the reset prompt in
`07-agent-prompts.md`, then checkpoint.

## A session is blocked

- It marks the task `BLOCKED` in its checkpoint and STATUS block, appends a block to
  `05-registry/change-requests.md`, and takes the next task that is not blocked. It does not wait idle and does
  not edit another seat's file.
- If every remaining task is blocked, it writes the checkpoint and stops. The human sees `blocked` in STATUS.
- The main session answers each change request. It either does the change, or grants a **lease**: a line in
  `05-registry/ownership.md` with path, seat and end condition, for example
  `lease: lib/ui/core/widgets/x.dart -> S2 until CR-T2-3 is merged`. A lease is removed when its work is merged.

## Something changed that affects every session

For example a new API fact. The main session appends a dated `NOTICE` block to `05-registry/change-requests.md`.
Each session rereads that file at the start of every task. A session that sees a notice affecting its task writes
that in its checkpoint and acts on it, but does not rewrite finished, merged work on its own.

## Moving S4 to T3

1. T5 is finished and merged into `main` by the human (gate G3).
2. In `~/arsita-wt/s4`: `git switch -c track/t3-leave main`.
3. The human pastes the T3 prompt. S4 starts with `04-tracks/T3-leave.md`.

## Merge order and gates

T5, T1, T2, T3, T4, then INT. Each merge: the session reports, the human runs `tool/verify.sh` in that
worktree (gate G3), the track does `git rebase main`, `tool/flutterw analyze` and `tool/flutterw test`, then the
human merges. A rebase conflict means someone broke ownership: stop and tell the main session.
INT is done by the main session on `track/int` after all five merges (gate G4: device test).

## What the main session must not do while sessions run

Edit a file a seat owns, merge without the human, run `tool/verify.sh` more than one worktree at a time, or kill a
build it did not start (NTFS rule).

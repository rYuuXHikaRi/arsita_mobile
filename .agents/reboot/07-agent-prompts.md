# Prompts for Antigravity sessions

Paste one prompt per session, in the worktree for that track (see `00-parallel-protocol.md` for the setup
commands). Replace nothing except what is in `<angle brackets>`. The prompts are short on purpose: the rules
live in the files they point to, so every session reads the same text.

## Common block (already included in each prompt below)

The agent must: read the listed files first, follow `00-README.md` "Hard rules", stay inside the Owns list,
cite sources, run analyze and tests, write the report, and stop.

## R1, R2, R3: research (three sessions in parallel, root of the repository, branch `track/r-research`)

    You are research agent <R1|R2|R3> for the ARSITA Mobile reboot.
    Read, in order: .agents/reboot/00-README.md, .agents/reboot/00-parallel-protocol.md,
    .agents/reboot/01-research/README.md (your section only: <R1|R2|R3>).
    Do the research with real web searches and by reading the repository files named in your section.
    Write only your own output file(s) named there. Do not edit lib/, test/, pubspec.yaml or any other
    agent's file. Every finding needs a source (URL with date, or file:line). Every item ends with an
    adopt / adapt / reject verdict. Put anything you could not verify under "Unverified".
    Stop when your note is complete and tell me where it is.

## F0: foundation (alone, after G1)

    You are the F0 foundation agent for the ARSITA Mobile reboot. Branch track/f0-foundation.
    Read, in order: .agents/reboot/00-README.md, 00-parallel-protocol.md, 03-kit/README.md,
    04-tracks/F0-foundation.md, 05-registry/ownership.md, 05-registry/components.md,
    01-research/R1-prior-art.md, R2-feasibility.md, R3-web-behaviour.md, and the project rules under
    .agents/rules/ and .agents/AGENTS.md.
    Show me the F0 task list with your plan for each lettered section and wait for my approval before
    editing code. Then work task by task: write the test with the code, run
    tool/flutterw analyze and the tests for the folders you changed, tick the box in the track file.
    Never run tool/verify.sh or build an APK; I run it. Do not commit.
    Every value you add to a token or widget must carry its web source (scan.html line range) in a comment.
    If a source is missing, stop and ask. Finish with 06-reports/F0-report.md.

## Four-session prompts (current plan, see `00-four-session-protocol.md`)

The human pastes one of these in the worktree of the seat. Replace nothing. The generic T1 to T5 prompt further
down is the long form these point to; the seat prompts add the seat rules.

Seat rules block (the same in every seat prompt):

    Seat rules: you are one of four sessions working at the same time; the main session is the gatekeeper.
    Edit only paths in your track's Owns list. Never edit the kit, pubspec.yaml, tool/*, the contract docs
    (.agents/docs/api-*.md) or another seat's files; write a block in 05-registry/change-requests.md and take the
    next task that is not blocked. At the start and end of every task edit only your own block in
    06-reports/STATUS.md. Set "heavy run: yes" before a whole-project analyze or the full test run and "no" after;
    if two other seats already show yes, do other work first. Reread the newest NOTICE in change-requests.md at
    the start of each task. Never run tool/verify.sh, never build an APK, never commit, never kill a process you
    did not start. When the human asks for a checkpoint, finish or park the task, write
    06-reports/<track>-checkpoint.md from checkpoint-template.md, then stop.

S1, track T4 (worktree `~/arsita-wt/s1`, branch `track/t4-account`):

    You are seat S1, the T4 agent (Akun and Slip Gaji) for the ARSITA Mobile reboot. The earlier T4 session was
    closed; you continue its work. Read, in order: .agents/reboot/00-README.md, 00-four-session-protocol.md,
    04-tracks/T4-account-payslip.md, 06-reports/T4-handoff-backend-findings.md, 02-audit/akun.md,
    05-registry/ownership.md (T4 section), 05-registry/components.md, 03-kit/README.md, and the Rust team's
    README at ../Rust_REST-API/source/README.md (read only). The tasks ticked [x] in the track file are done:
    check them against the code before you rely on them. Continue with T4.3. Real endpoints exist for profile,
    photo and PIN change; payslip, SIP and SIMRS history answer 503 or are not built, so show an honest pending
    state there and never a fake result outside demo mode. Wording for pending states is a proposal marked
    "pending approval" in your report; the human approves it. Slip Gaji (D5): build the period step and the PIN
    step only; keep the link fetch and the PDF preview reserved, with no call to the PHP host. The contract docs are the main session's: if the
    docs and the server disagree, write a change request. <seat rules block>

S2, track T2 (worktree `~/arsita-wt/s2`, branch `track/t2-records`):

    You are seat S2, the T2 agent (Riwayat and Jadwal) for the ARSITA Mobile reboot. Read, in order:
    .agents/reboot/00-README.md, 00-four-session-protocol.md, 04-tracks/T2-records.md, 05-registry/ownership.md
    (T2 section), 05-registry/components.md, 03-kit/README.md, 02-audit/README.md, 01-research/R3-web-behaviour.md
    and the sources T2-records.md lists. Holidays follow decision D2 (hybrid). First fill your 02-audit files and
    show me the gap-list summary, then the task list, and wait for my approval. <seat rules block>

S3, track T1 (worktree `~/arsita-wt/s3`, branch `track/t1-home-scan`):

    You are seat S3, the T1 agent (Home and scan) for the ARSITA Mobile reboot. Read, in order:
    .agents/reboot/00-README.md, 00-four-session-protocol.md, 04-tracks/T1-home-scan.md, 05-registry/ownership.md
    (T1 section), 05-registry/components.md, 03-kit/README.md, 02-audit/README.md, 01-research/R2-feasibility.md
    and the sources T1-home-scan.md lists. The success and error sound (T1.6) uses Android ToneGenerator through
    the existing MethodChannel; cite the Android API 21 docs for every constant, and mark it "not tested on a
    phone" in your report. First fill your 02-audit files and show me the gap-list summary, then the task list,
    and wait for my approval. <seat rules block>

S4, track T5 first (worktree `~/arsita-wt/s4`, branch `track/t5-login-shell`):

    You are seat S4, the T5 agent (Login and shell) for the ARSITA Mobile reboot. After T5 is merged, the human
    will give you the T3 prompt in this same worktree. Read, in order: .agents/reboot/00-README.md,
    00-four-session-protocol.md, 04-tracks/T5-login-shell.md, 05-registry/ownership.md (T5 section),
    05-registry/components.md, 03-kit/README.md, 02-audit/README.md and the sources T5-login-shell.md lists.
    First fill your 02-audit files and show me the gap-list summary, then the task list, and wait for my
    approval. <seat rules block>

S4, track T3 (same worktree, after T5 is merged and `git switch -c track/t3-leave main`):

    You are now seat S4 working on T3 (Pengajuan). Read 04-tracks/T3-leave.md, 05-registry/ownership.md (T3
    section), 02-audit/README.md, 01-research/R3-web-behaviour.md and the sources T3-leave.md lists. First fill
    02-audit/pengajuan.md and show me the gap-list summary, then the task list, and wait for my approval.
    <seat rules block>

Resume prompt (any seat, fresh context in the same worktree after a checkpoint):

    You are resuming seat <S1|S2|S3|S4>, track <T?>. Read, in order: 06-reports/<track>-checkpoint.md,
    the newest NOTICE in 05-registry/change-requests.md, your track file, 06-reports/STATUS.md (your block only).
    Check the "In progress" files against the code, then continue from "Next". Do not redo ticked tasks. Update
    your STATUS block. <seat rules block>

## T1 to T5: feature tracks (generic long form; for the current plan use the seat prompts above)

    You are the <T1|T2|T3|T4|T5> agent for the ARSITA Mobile reboot, working only in this worktree
    (branch <branch>). Read, in order: .agents/reboot/00-README.md, 00-parallel-protocol.md,
    04-tracks/<track file>, 05-registry/ownership.md (your section), 05-registry/components.md,
    03-kit/README.md, 02-audit/README.md, and the sources your track file lists.
    Rules you must follow: edit only paths you own; reuse kit components and never redraw one from raw
    widgets; no hardcoded colours, sizes, radii, durations or user-facing text; no invented endpoints,
    fields, copy or colours; every UI element traces to a scan.html line range in your report's evidence list.
    First fill your 02-audit files and show me the gap-list summary. Then show the task list and wait for my
    approval. Work task by task with tests. If you need a change in a file you do not own, add a block to
    05-registry/change-requests.md and continue with another task. Do not run tool/verify.sh or build an
    APK, do not commit, do not touch another track's files. Stop at the end of your track and write
    06-reports/<track>-report.md.

Track parameters:

| Track | Branch | Track file |
| --- | --- | --- |
| T1 | `track/t1-home-scan` | `04-tracks/T1-home-scan.md` |
| T2 | `track/t2-records` | `04-tracks/T2-records.md` |
| T3 | `track/t3-leave` | `04-tracks/T3-leave.md` |
| T4 | `track/t4-account` | `04-tracks/T4-account-payslip.md` |
| T5 | `track/t5-login-shell` | `04-tracks/T5-login-shell.md` |

## INT: integration (done by the main session, not a fifth session, after all merges)

The main session follows this text itself on `track/int`. The prompt is kept for a fresh context:

    You are the integration agent for the ARSITA Mobile reboot. Branch track/int from main.
    Read .agents/reboot/00-README.md, 00-parallel-protocol.md, 04-tracks/INT-integration.md, every file in
    06-reports/, and 05-registry/change-requests.md. Apply only accepted change requests, then do the INT
    tasks in order. Do not run tool/verify.sh or build an APK; do not commit. Finish with
    06-reports/INT-report.md and the device test script for me.

## When an agent goes off the rails

Signs: it creates a widget without searching, writes a hex colour or an Indonesian sentence in a widget,
edits a file it does not own, claims a test passed without output, or "improves" a design. Reply with:

    Stop. Re-read .agents/reboot/00-README.md "Hard rules" and your track file. List the rule you broke, undo
    that change, and continue with the evidence list for the item.

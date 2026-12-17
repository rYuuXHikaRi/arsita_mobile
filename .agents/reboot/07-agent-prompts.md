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

## T1 to T5: feature tracks (five sessions in parallel, one worktree each, after tag kit-v1)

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

## INT: integration (one session, after all merges)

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

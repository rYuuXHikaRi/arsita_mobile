# Parallel protocol

How several Antigravity sessions work at the same time without breaking each other.

> **Current plan: four sessions plus the main session.** Seats, worktrees, status board, interruptions and
> merge order are in `00-four-session-protocol.md`. Where it differs from the "Phases" table and "Setup"
> below (five worktrees T1 to T5, INT as a separate session), the four-session file wins. Ownership, change
> requests, rules while running, gates and stop conditions below still apply.

## Principles

- **One session = one track = one git worktree = one branch.** Sessions never share a working directory.
- **Disjoint ownership.** Each file belongs to exactly one track (`05-registry/ownership.md`). Two tracks
  never edit the same file, so there is nothing to conflict on.
- **Contracts first.** Anything used by two or more tracks (shared repositories, models, kit widgets,
  routing and provider wiring) is built once, in F0, then **frozen** (tag `kit-v1`). Tracks consume it.
- **Shared state is append-only documents.** The only files several sessions may write are the ones in
  `05-registry/` and `06-reports/`, and each only in its own section or file (see below).
- **Humans pass the gates and merge.** Agents never merge, commit or push.

## Phases and what may run together

| Step | Sessions in parallel | Why it is safe |
| --- | --- | --- |
| R | R1, R2, R3 | Each writes only its own file in `01-research/` |
| F0 | F0 alone | It changes shared files, so nothing else runs |
| T1–T5 | all five | Disjoint paths, frozen kit, per-feature wiring files |
| INT | one session | Integration touches many files |

## Setup (human, once per track)

Worktrees live on the **home partition**, not the NTFS drive, for speed and to avoid NTFS read-only incidents.

    cd /mnt/01DC2C82739B23F0/Shigoto/MagangHub/ARSITA/Mobile-forked
    git tag kit-v1                                   # only after Gate G2, on the merged F0 commit
    mkdir -p ~/arsita-wt
    git worktree add ~/arsita-wt/t1 -b track/t1-home-scan kit-v1
    git worktree add ~/arsita-wt/t2 -b track/t2-records  kit-v1
    git worktree add ~/arsita-wt/t3 -b track/t3-leave    kit-v1
    git worktree add ~/arsita-wt/t4 -b track/t4-account  kit-v1
    git worktree add ~/arsita-wt/t5 -b track/t5-login-shell kit-v1
    for t in t1 t2 t3 t4 t5; do cp env/dev.json ~/arsita-wt/$t/env/dev.json 2>/dev/null; done
    # in each worktree:  tool/flutterw pub get

For F0 and R use `track/f0-foundation` and `track/r-research` from `main` the same way.
`env/dev.json` is ignored by git and is copied by hand; it must never be committed.

## Rules while running

1. Work only inside your worktree. Open Antigravity at `~/arsita-wt/<track>`.
2. Edit only paths in your track's **Owns** list. New files go only under your own directories.
3. **Never edit the kit** (`lib/ui/core/**`), the theme, `lib/routing/router.dart`,
   `lib/config/dependencies.dart`, shared repositories or `tool/verify.sh` from a track. Instead:
   - write a request in `05-registry/change-requests.md` (append one block, template inside), and
   - continue with other tasks, or use a **local, clearly marked stand-in inside your own folder**
     named `// TODO(kit-request CR-<n>)` that is deleted when the request is fulfilled. Stand-ins may not be
     copied by other tracks.
4. Wiring: you own `lib/routing/feature_routes/<your_feature>_routes.dart` and
   `lib/config/feature_providers/<your_feature>_providers.dart`. F0 created them as stubs. `router.dart` and
   `dependencies.dart` only compose them and are never touched by tracks.
5. **Concurrency of builds.** Run `tool/flutterw analyze` and `tool/flutterw test <your folders>` freely.
   Run the **full** `tool/flutterw test` at most once at the end of a task. **Agents never run
   `tool/verify.sh` or build an APK** (Gradle is memory hungry and NTFS is risky). The human runs
   `tool/verify.sh` at each gate.
6. Do not kill running processes you did not start.
7. If you find a bug or missing thing outside your ownership, log it in `change-requests.md` and move on.

## Gates

- **G1 (after R):** human reads `01-research/` conclusions; confirms D1–D8; approves any new package.
- **G2 (after F0):** human runs `tool/verify.sh`, reviews the kit against `03-kit/README.md`, merges F0,
  tags `kit-v1`. After this tag the kit API is frozen. Fixes to it go through change requests and are done
  by **one** integrator session, followed by a rebase of all tracks.
- **G3 (per track):** human reads the report, runs `tool/verify.sh` in that worktree, compares with the web,
  and merges.
- **G4 (after INT):** device test and sign-off.

## Merge order

F0 → T5 → T1 → T2 → T3 → T4. T5 goes first because the shell and login are what every other screen sits in.
Before merging, a track does `git rebase main`, then `tool/flutterw analyze` and
`tool/flutterw test`. Because ownership is disjoint, the rebase should have no conflicts. **A conflict means
somebody broke ownership: stop and tell the human.**

## Shared documents and how to write them safely

- `05-registry/components.md`: F0 owns it. Tracks only read it.
- `05-registry/change-requests.md`: append-only. Each request is one block with a unique id
  `CR-<track>-<number>` (for example `CR-T2-1`). Never edit another track's block. The integrator sets the
  status line.
- `06-reports/<track>-report.md`: one file per track, so there is no clash.
- `02-audit/<screen>.md`: owned by the track that owns the screen (F0 creates the empty files).

## Stop conditions (an agent must stop and report, not improvise)

- A source (line range, endpoint, field) is missing or contradicts another source.
- The task needs a file outside the Owns list.
- A new package seems necessary.
- A test cannot be made to pass without changing a frozen file.
- Anything touching secrets, server addresses, PINs or real employee data (this repository is public).

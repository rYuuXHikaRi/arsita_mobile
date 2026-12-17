# Reports

One file per track: `<track>-report.md` (for example `T2-report.md`). Written by the track's agent at the end,
and a short `G<n>-gate.md` by the human at each gate if wanted.

## Template

    # <track> report
    Date: YYYY-MM-DD   Branch: track/<name>   Base: kit-v1 (or main commit)

    ## What changed
    - <file or area>: <one line>

    ## Evidence list (every UI element and behaviour traced to its source)
    - <element> — scan.html:L<from>-<to> | js/<file>:L<from>-<to> | api-contract.md "<section>" | research R<n>

    ## Reuse statement
    - Reused: <kit components used>
    - Created in feature folder: <name> — why it is not a kit component (used by one screen only)
    - Kit requests filed: CR-… (or none)

    ## Parity
    - 02-audit/<screen>.md: <n> rows ok, <n> deviations (list ids), <n> open (list ids)

    ## Verified (commands actually run, with the result line)
    - `tool/flutterw analyze`: <result>
    - `tool/flutterw test <paths>`: <result>
    - `tool/check_tokens.sh`: <result>

    ## Not verified / needs a human
    - <items; "none" only if truly none>

    ## Decisions defaulted (D1–D8) and open questions
    - <list>

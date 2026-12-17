# Change requests

Append-only. This is how a track asks for something in a file it does not own. Add one block at the **end**
of the file; never edit another track's block. The integrator (human or the INT session) sets `Status`.

Statuses: `open`, `accepted`, `done (<commit or tag>)`, `rejected (<reason>)`.

## Template

    ### CR-<track>-<n>: <short title>
    - Track: T<n>   Date: YYYY-MM-DD
    - Need: <what is missing, one or two sentences>
    - Evidence: <scan.html:L…, audit row id, or API contract line>
    - Wanted change: <file and the smallest change, or "new component X with these parameters">
    - Workaround meanwhile: <local stand-in path marked TODO(kit-request CR-<track>-<n>), or "none, blocked">
    - Status: open

## Requests

(none yet)

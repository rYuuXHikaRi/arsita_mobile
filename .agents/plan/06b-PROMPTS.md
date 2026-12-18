# Prompts for plan 06b (paste each into its own session in this repo)

Order: **Prompt A** needs nothing else. **Prompt B** can start at once, but its live test needs the Rust route
`POST /v1/payslip/pdf` (request in the Rust repo's `.agents/`). Stop at the end of each prompt for review.

## Prompt A: DEVICE_MISMATCH messages

```
Read .agents/AGENTS.md, then .agents/plan/06b-payslip-preview-and-device-messages.md, Part 1 only.
Implement Part 1: ApiException gets an optional `reason` (filled in lib/data/services/api/api_client.dart),
and ErrorMessages maps the four DEVICE_MISMATCH reasons (bound_other_device, device_used_by_other,
invalid_device_id, session_device_changed) to the Indonesian texts in the plan; an unknown or missing reason keeps
the current generic sentence. Sign-out behaviour stays decided by the code, not the reason. The app must never show
the server's message text. Add tests for each reason, the fallback, and that the session is still lost for every reason.
Run tool/verify.sh (do not kill builds). Do not commit. Report what you could not check; session_device_changed
needs a real phone, so list it as unchecked.
```

## Prompt B: payslip viewer

```
Read .agents/AGENTS.md, .agents/docs/compatibility.md, .agents/rules/android-compatibility.md and ui-design.md, then
.agents/plan/06b-payslip-preview-and-device-messages.md, Part 2 ("Chosen design" and everything it refers to).
Do these in order and STOP after each numbered step for my review:
1. Package proof only: add pdfx 2.11.1 with an explicit version, build with minSdk 21, pass the 16 KB alignment check,
   run on an API 21 emulator if one is available, record the result in docs/compatibility.md. If it fails, do not
   force it: report the failure and the alternatives.
2. Data layer: ApiClient raw-bytes response, PayslipDocument, PayslipRepository.fetchDocument(period, pin) calling
   POST /v1/payslip/pdf, plus the fake repository with a tiny bundled one-page PDF. All rules and tests in the plan
   (PDF content type and %PDF- check, 5 MB cap, no logging of body or PIN, error mapping with fixed app texts).
3. Preview screen like the web (header, zoom bar 80-300%, pages, Download Slip Gaji, Tutup, loading, not found),
   obeying rules/ui-design.md; FLAG_SECURE only while it is open; Download through the system file picker via the
   existing MethodChannel in MainActivity.kt; the PIN is never kept.
4. Update the docs listed in the plan's task list.
Run tool/verify.sh after steps 2 and 3. Do not commit. The repo is public: no addresses, secrets, real PINs or
employee data. Report what you could not check (real phone, mobile data, live Rust route).
```

## Working rule

Test against the local simulation only (see `env/README.md` for the local-simulation env file). Do not contact or change any real
server, and do not suggest deploying. The owner decides when a deployment happens.

# Web behaviour: Login (`index.html`)

Source method: measured in Microsoft Edge 159.0.4402.55 headless at `390x844` (`mobile: true`, `deviceScaleFactor: 3`) via CDP `getComputedStyle()` / `getBoundingClientRect()` and verified against CSS/JS source (`index.html`, `css/style.css`).

## Element order (`index.html:L178-213`)

1. Full-viewport background (`body`, `index.html:L16-31`): `../assets/image/bg-arsita.jpg` (`background-size: cover`, `background-position: center`), `display: flex; flex-direction: column; align-items: center; justify-content: center; height: 100vh`.
2. `.header-app` (`index.html:L179-182`): `position: absolute; top: 15px;`, containing `<img src="../assets/image/logo-arsita.png" alt="logo" class="logo-app">`. (Text header `ARSITA - RSUP Dr. Sitanala` is commented out at `L181`.)
3. `.card` (`index.html:L184-213`): glassmorphic centered container (`margin-top: 60px`):
   1. `.title-wrap` (`L186-189`):
      - `<span class="badge-arsita">ARSITA</span>`
      - `<div class="subtitle">Absensi Pegawai RSUP Dr. Sitanala</div>`
   2. `<h3>Masukkan PIN</h3>` (`L191`)
   3. `<input id="pinDisplay" type="password" disabled>` (`L192`)
   4. `<div id="loaderCard">` (`L194-197`, hidden by default `display: none`): spinner `<div></div>` + `<span>Memproses...</span>`
   5. `.keypad` (`L199-212`): 3x4 grid of `<div class="key" onclick="...">`:
      - Row 1: `1`, `2`, `3`
      - Row 2: `4`, `5`, `6`
      - Row 3: `7`, `8`, `9`
      - Row 4: `⌫` (`backspace()`), `0`, `C` (`clearPIN()`)

## Copy (exact strings)

- Title: `ARSITA | RSUP Dr. Sitanala` (`index.html:L7`)
- Badge: `ARSITA` (`index.html:L187`)
- Subtitle: `Absensi Pegawai RSUP Dr. Sitanala` (`index.html:L188`)
- Prompt heading: `Masukkan PIN` (`index.html:L191`)
- Loader text: `Memproses...` (`index.html:L196`)
- Keys: `1`–`9`, `⌫`, `0`, `C` (`index.html:L200-211`)
- Validation warning (`index.html:L247-252`): title `PIN Tidak Valid`, text `PIN minimal 6 digit`, button `OK`
- Success alert (`js/app.js:L110-116`): title `Login Berhasil`, text `Selamat datang 👋` (1200 ms timer, no confirm button)
- Error alert (`js/app.js:L121-125`): title `Login Gagal`, text `j.message || "PIN salah"`
- Network error alert (`js/app.js:L129-133`): title `Gagal`, text `Gagal terhubung ke server (login)`

## States, validation, and transitions

1. **Platform gate** (`index.html:L6`, `js/platform-gate.js:L1-36`): runs before body; blocks non-iOS browsers with English message (`Please use the app from Play Store` on Android, `This page is only available on iPhone and iPad.` otherwise). *App must omit this per `.agents/rules/ui-design.md`.*
2. **Idle / Typing** (`index.html:L216-240`):
   - `MAX = 6` (`L217`).
   - Tap key (`press(n)`): if `pin.length < 6`, appends digit, sets `pinDisplay.value = '*'.repeat(pin.length)`, calls `navigator.vibrate(50)` (`L221-232`).
   - Tap `⌫`: removes last character, updates display, vibrates 50 ms (`L239`).
   - Tap `C`: clears `pin`, updates display, vibrates 50 ms (`L240`).
   - Auto-submit: when `pin.length === 6`, schedules `submitPIN()` after `50 ms` (`L234-236`).
3. **Submitting** (`index.html:L245-266`):
   - Guards `pin.length < 6` with SweetAlert2 warning (`L246-254`).
   - Shows `#loaderCard` (`display: block`, `L242, L256`), waits `50 ms`, calls `login_pin(pin)` (`js/app.js:L91-135`), hides `#loaderCard` in `finally` (`L262-264`).
   - `login_pin` reads/generates persistent `device_id` in `localStorage` (`crypto.randomUUID()` fallback `"d-<ts>-<rand>"`, `js/app.js:L66-88`).
   - Sends `POST auth/login_pin` with `{ pin, device_id }` (`js/app.js:L95-99`).
4. **Success** (`js/app.js:L103-118`):
   - Stores `jwt`, `user_name`, `profile_photo_url`, and `profile_completion_notice` (`tipe_pegawai_id`, `jeniskelamin` if missing).
   - Shows SweetAlert2 success toast/modal for `1200 ms`, then navigates to `scan.html` (`L117`).
5. **Failure** (`js/app.js:L120-134`):
   - Unthemed SweetAlert2 error dialog; PIN remains in `pinDisplay` (not auto-cleared by JS).

## Computed styles at 390x844 (measured in Edge 159 + CSS source)

| Element | Computed style & box at 390x844 | Source |
| --- | --- | --- |
| `body` | `font-family: Inter, system-ui, Arial`; `height: 100vh`; `bg-arsita.jpg` cover center | `index.html:L16-31` |
| `.logo-app` | `100 x 100 px`, `margin: 10px 0 5px`, positioned in `.header-app` at `top: 15px` | `index.html:L33-51` |
| `.card` | **`366 x 475 px`** (`width: 320px` + `padding: 22px` + `1px` border, content-box); `bg: rgba(255,255,255,0.25)`; `backdrop-filter: blur(10px)`; `border-radius: 30px`; `margin-top: 60px`; `border: 1px solid rgba(255,255,255,0.3)`; `box-shadow: 0 10px 30px rgba(0,0,0,0.15)` | `index.html:L53-66` |
| `.badge-arsita` | `186.9 x 46 px`; `background: linear-gradient(135deg, #8B5E3C, #A47148)`; `color: #fff`; `font-size: 36px`; `font-weight: 700`; `padding: 1px 20px`; `border-radius: 999px`; `letter-spacing: 2.5px` | `index.html:L150-160` |
| `.subtitle` | `320 x 17 px`; `margin-top: 6px`; `font-size: 14px`; `font-weight: 400`; `color: #555` | `index.html:L163-167` |
| `h3` ("Masukkan PIN") | `320 x 20 px`; `margin-top: 10px`; `font-size: 16px`; `font-weight: 700`; `color: #222` | `index.html:L170-174` |
| `#pinDisplay` | `320 x 48 px`; `border-radius: 10px`; `border: 1px solid #e6e9ef`; `background: #f7f9fc`; `font-size: 26px`; `letter-spacing: 10px`; `padding: 6px 10px 10px`; `margin-bottom: 14px`; `text-align: center` | `index.html:L74-86`, `css/style.css:L14-20` |
| `#loaderCard` spinner | `30x30px` circle, `4px solid #f3f3f3`, `border-top: 4px solid #2563eb`, `1s linear infinite`; label `14px` `#2563eb`, `margin-top: 6px` | `index.html:L112-132` |
| `.keypad` | `320 x 246 px`; CSS Grid `3 columns (1fr)`, `gap: 10px` | `index.html:L88-92` |
| `.key` | `100 x 54 px`; `background: #fff`; `border: 1px solid #e0e6f0`; `border-radius: 10px`; `padding: 14px 0`; `font-size: 20px`; `font-weight: 600`; `color: #111` (note: non-semantic `<div>`, not `<button>`) | `index.html:L94-109` |

## Defects & rules notes

- Keypad keys are `<div>` elements without `role="button"` or keyboard focus (`index.html:L200-211`); `.agents/rules/ui-design.md` requires real buttons with semantics and >= 48 dp targets.
- Login alerts use default unthemed SweetAlert2 (`js/app.js:L110-133`); `.agents/rules/ui-design.md` requires themed dialogs.
- Backdrop blur (`backdrop-filter: blur(10px)`) on `.card`: replace with plain translucent/dimmed surface on old Android GPUs per `.agents/rules/ui-design.md`.
- Web posts to `auth/login_pin`; app API contract uses `POST /v1/login` (`.agents/docs/api-contract.md:L24`), handling `INVALID_PIN` (401) and `PIN_LIMIT` (429, disable keypad for `retry_after_seconds`, `api-contract.md:L73, L85`).

# Token and string leaks: baseline (F0.1)

Measured at the start of F0 on branch `track/f0-foundation` (from `main` at `8d19293`), over `lib/ui/**.dart`
**outside** `lib/ui/core/themes/`. This is the baseline for `tool/token_baseline.txt` (F0.7).

Method: a regex scan with one pattern per column (script kept out of the repo). A line with two matches counts
twice.

- `Color/Colors`: `Color(0x`, `Color.fromARGB(`, `Color.fromRGBO(`, any `Colors.<name>` (this includes
  `Colors.transparent`, which the guard will later allow).
- `fontSize`: `fontSize:`
- `BorderRadius.circular`: `BorderRadius.circular(`
- `EdgeInsets`: `EdgeInsets.all|symmetric|only|fromLTRB(`
- `Duration(ms)`: `Duration(milliseconds`
- `Inline string`: a quoted literal containing a letter and either a space or a capital first letter, outside
  comments, imports, plain identifiers and paths. It is a **heuristic**: it also hits data (the daily quote
  list) and view-model messages, and it can miss strings built in other ways. F0 refines it in F0.7.

| Pattern | All of lib/ui (outside themes/) | lib/ui/core only |
| --- | ---: | ---: |
| Color/Colors | 54 | 16 |
| fontSize | 43 | 9 |
| BorderRadius.circular | 29 | 8 |
| EdgeInsets | 54 | 14 |
| Duration(ms) | 6 | 1 |
| Inline string | 209 | 10 |
| **Total** | **395** | **58** |

## Per file

| File | Color/Colors | fontSize | BorderRadius.circular | EdgeInsets | Duration(ms) | Inline string | Total |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `lib/ui/account/widgets/account_overlay.dart` | 4 | 8 | 2 | 2 | 0 | 22 | 38 |
| `lib/ui/core/widgets/arsita_button.dart` | 3 | 1 | 2 | 1 | 0 | 0 | 7 |
| `lib/ui/core/widgets/arsita_card.dart` | 0 | 0 | 1 | 1 | 0 | 0 | 2 |
| `lib/ui/core/widgets/arsita_confirm_dialog.dart` | 2 | 2 | 1 | 2 | 0 | 2 | 9 |
| `lib/ui/core/widgets/arsita_dialog.dart` | 4 | 2 | 1 | 4 | 0 | 2 | 13 |
| `lib/ui/core/widgets/arsita_select_field.dart` | 0 | 1 | 2 | 1 | 0 | 0 | 4 |
| `lib/ui/core/widgets/arsita_toast.dart` | 4 | 1 | 1 | 1 | 1 | 0 | 8 |
| `lib/ui/core/widgets/demo_banner.dart` | 3 | 2 | 0 | 1 | 0 | 2 | 8 |
| `lib/ui/core/widgets/empty_view.dart` | 0 | 0 | 0 | 1 | 0 | 1 | 2 |
| `lib/ui/core/widgets/error_view.dart` | 0 | 0 | 0 | 1 | 0 | 2 | 3 |
| `lib/ui/core/widgets/loading_view.dart` | 0 | 0 | 0 | 1 | 0 | 1 | 2 |
| `lib/ui/home/daily_quotes.dart` | 0 | 0 | 0 | 0 | 0 | 18 | 18 |
| `lib/ui/home/view_models/home_viewmodel.dart` | 0 | 0 | 0 | 0 | 1 | 20 | 21 |
| `lib/ui/home/widgets/home_screen.dart` | 0 | 8 | 4 | 7 | 0 | 14 | 33 |
| `lib/ui/location_check/widgets/location_check_screen.dart` | 0 | 0 | 0 | 6 | 0 | 32 | 38 |
| `lib/ui/location_gate/widgets/checking_screen.dart` | 0 | 0 | 0 | 2 | 0 | 4 | 6 |
| `lib/ui/location_gate/widgets/location_blocked_screen.dart` | 0 | 0 | 1 | 3 | 0 | 5 | 9 |
| `lib/ui/login/view_models/login_viewmodel.dart` | 0 | 0 | 0 | 0 | 0 | 8 | 8 |
| `lib/ui/login/widgets/login_screen.dart` | 6 | 8 | 5 | 7 | 0 | 15 | 41 |
| `lib/ui/scan/view_models/scan_viewmodel.dart` | 0 | 0 | 0 | 0 | 2 | 19 | 21 |
| `lib/ui/scan/widgets/scan_screen.dart` | 17 | 6 | 7 | 8 | 1 | 33 | 72 |
| `lib/ui/shell/arsita_shell.dart` | 11 | 4 | 2 | 5 | 1 | 8 | 31 |
| `lib/ui/shell/placeholder_overlay_screen.dart` | 0 | 0 | 0 | 0 | 0 | 1 | 1 |

## Line numbers

### `lib/ui/account/widgets/account_overlay.dart`

- Color/Colors: 194, 206, 215, 231
- fontSize: 64, 93, 103, 110, 118, 126, 216, 225
- BorderRadius.circular: 197, 202
- EdgeInsets: 86, 199
- Inline string: 39, 40, 41, 42, 75, 78, 79, 101, 108, 117, 124, 137, 138, 140, 141, 147, 148, 150, 151, 160, 160, 168

### `lib/ui/core/widgets/arsita_button.dart`

- Color/Colors: 43, 66, 108
- fontSize: 98
- BorderRadius.circular: 111, 121
- EdgeInsets: 115

### `lib/ui/core/widgets/arsita_card.dart`

- BorderRadius.circular: 41
- EdgeInsets: 11

### `lib/ui/core/widgets/arsita_confirm_dialog.dart`

- Color/Colors: 81, 89
- fontSize: 112, 122
- BorderRadius.circular: 91
- EdgeInsets: 83, 84
- Inline string: 14, 34

### `lib/ui/core/widgets/arsita_dialog.dart`

- Color/Colors: 41, 45, 68, 90
- fontSize: 69, 79
- BorderRadius.circular: 46
- EdgeInsets: 43, 56, 101, 106
- Inline string: 17, 89

### `lib/ui/core/widgets/arsita_select_field.dart`

- fontSize: 35
- BorderRadius.circular: 55, 59
- EdgeInsets: 50

### `lib/ui/core/widgets/arsita_toast.dart`

- Color/Colors: 32, 41, 50, 56
- fontSize: 58
- BorderRadius.circular: 38
- EdgeInsets: 35
- Duration(ms): 74

### `lib/ui/core/widgets/demo_banner.dart`

- Color/Colors: 19, 31, 43
- fontSize: 33, 43
- EdgeInsets: 24
- Inline string: 29, 40

### `lib/ui/core/widgets/empty_view.dart`

- EdgeInsets: 23
- Inline string: 9

### `lib/ui/core/widgets/error_view.dart`

- EdgeInsets: 24
- Inline string: 10, 12

### `lib/ui/core/widgets/loading_view.dart`

- EdgeInsets: 15
- Inline string: 7

### `lib/ui/home/daily_quotes.dart`

- Inline string: 7, 8, 9, 12, 13, 14, 17, 18, 19, 22, 23, 24, 40, 42, 44, 46, 49, 50

### `lib/ui/home/view_models/home_viewmodel.dart`

- Duration(ms): 269
- Inline string: 71, 75, 114, 160, 260, 261, 281, 282, 291, 292, 299, 300, 310, 312, 314, 315, 321, 322, 353, 355

### `lib/ui/home/widgets/home_screen.dart`

- fontSize: 219, 347, 356, 423, 479, 490, 526, 535
- BorderRadius.circular: 335, 417, 457, 467
- EdgeInsets: 106, 209, 327, 384, 414, 454, 519
- Inline string: 83, 89, 124, 133, 167, 246, 255, 264, 273, 392, 393, 402, 403, 420

### `lib/ui/location_check/widgets/location_check_screen.dart`

- EdgeInsets: 78, 114, 154, 240, 284, 326
- Inline string: 33, 44, 50, 57, 89, 127, 164, 200, 209, 235, 236, 237, 245, 250, 252, 256, 257, 259, 261, 262, 262, 264, 277, 278, 278, 289, 294, 298, 302, 306, 308, 309

### `lib/ui/location_gate/widgets/checking_screen.dart`

- EdgeInsets: 42, 46
- Inline string: 65, 71, 77, 91

### `lib/ui/location_gate/widgets/location_blocked_screen.dart`

- BorderRadius.circular: 89
- EdgeInsets: 36, 40, 86
- Inline string: 59, 67, 74, 102, 102

### `lib/ui/login/view_models/login_viewmodel.dart`

- Inline string: 107, 108, 117, 122, 125, 127, 130, 133

### `lib/ui/login/widgets/login_screen.dart`

- Color/Colors: 64, 87, 90, 113, 234, 402
- fontSize: 114, 126, 135, 276, 285, 296, 308, 417
- BorderRadius.circular: 88, 108, 222, 404, 409
- EdgeInsets: 68, 85, 102, 219, 266, 345, 352
- Inline string: 34, 111, 122, 132, 156, 168, 215, 292, 304, 338, 359, 388, 389, 389, 390

### `lib/ui/scan/view_models/scan_viewmodel.dart`

- Duration(ms): 68, 69
- Inline string: 242, 243, 260, 262, 277, 278, 283, 285, 290, 301, 303, 316, 333, 343, 348, 362, 364, 377, 389

### `lib/ui/scan/widgets/scan_screen.dart`

- Color/Colors: 128, 142, 154, 167, 187, 203, 219, 312, 352, 367, 398, 500, 501, 513, 589, 664, 690
- fontSize: 368, 377, 400, 442, 665, 675
- BorderRadius.circular: 338, 347, 393, 435, 639, 652, 687
- EdgeInsets: 322, 332, 387, 409, 429, 497, 632, 636
- Duration(ms): 273
- Inline string: 131, 134, 145, 157, 160, 170, 171, 173, 175, 190, 192, 194, 196, 206, 208, 210, 212, 222, 224, 226, 228, 364, 365, 374, 396, 421, 438, 563, 570, 574, 592, 595, 597

### `lib/ui/shell/arsita_shell.dart`

- Color/Colors: 24, 87, 116, 133, 148, 156, 166, 183, 189, 313, 321
- fontSize: 134, 167, 190, 322
- BorderRadius.circular: 149, 184
- EdgeInsets: 96, 102, 143, 178, 308
- Duration(ms): 304
- Inline string: 14, 70, 187, 222, 227, 232, 237, 242

### `lib/ui/shell/placeholder_overlay_screen.dart`

- Inline string: 26


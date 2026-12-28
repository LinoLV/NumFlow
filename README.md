<div align="center">

# NumFlow

**A fast, privacy-first offline calculator built with Flutter & Dart.**

![Flutter](https://custom-icon-badges.demolab.com/badge/Flutter-3.50.4-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://custom-icon-badges.demolab.com/badge/Dart-3.14.4-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Offline](https://custom-icon-badges.demolab.com/badge/100%25%20Offline-No%20Internet-2ea44f?style=for-the-badge&logo=shield-check&logoColor=white)
![No Ads](https://custom-icon-badges.demolab.com/badge/Privacy-No%20Ads%20%7C%20No%20Telemetry-6f42c1?style=for-the-badge&logo=eye-closed&logoColor=white)

<br/>

<img src="screenshot.png" alt="NumFlow App Screenshot" width="320" />

</div>

---

No internet permission, no accounts, no ads, no telemetry — every calculation happens locally on your device.

## Platform Support

| Platform | Status |
| :--- | :--- |
| **Android** | ![Supported](https://custom-icon-badges.demolab.com/badge/Supported-2EA44F?style=flat-square&logo=android&logoColor=white) |
| **Windows** | ![Supported](https://custom-icon-badges.demolab.com/badge/Supported-0078D6?style=flat-square&logo=windows&logoColor=white) |
| **Linux** | ![Under Development](https://custom-icon-badges.demolab.com/badge/Under%20Development-EAB308?style=flat-square&logo=linux&logoColor=white) |
| **iOS / iPadOS / macOS** | ![Coming Soon](https://custom-icon-badges.demolab.com/badge/Coming%20Soon-6B7280?style=flat-square&logo=apple&logoColor=white) |

## Features

### 🔢 Shortcuts for Large Numbers
Use single-letter suffixes anywhere inside an expression (`1l + 10l`, `1c + 50l`, `2m × 3`, `(1m + 1) ÷ 2`). Tap `k / l / m / c / b / t` on the keypad or type them on a physical keyboard:

| Shortcut | Value | Unit |
| :---: | :--- | :--- |
| `1k` | `1,000` | Thousand |
| `1l` | `1,00,000` | Lakh |
| `1m` | `10,00,000` | Million (`10l`) |
| `1c` | `1,00,00,000` | Crore (`10m`) |
| `1b` | `1,00,00,00,000` | Billion |
| `1t` | `10,00,00,00,00,000` | Trillion |

> **Number Grouping:** Switch between **Indian** (`1,00,000`, default) and **International** (`100,000` / `1,000,000`) formatting anytime in Appearance settings.

### ⌨️ Two Switchable Layouts
* **Traditional:** Classic calculator keypad paired with a shortcut/function strip.
* **Keyboard:** Editable expression field with a compact shortcut and operator keyboard.
* **Full PC Keyboard Support:** Works in both layouts (`0–9`, `+ - * / x ^ ( ) % k l m c b t`, `Enter` to evaluate, `Backspace`, and `Esc`/`Delete` to clear).

### 🧮 Math & History
* **Operators:** `+`, `−`, `×`, `÷`, `^` (right-associative), brackets, unary signs, postfix `%` (`÷100`), grouping commas, and scientific notation.
* **Local History:** Automatically saves your last 100 calculations locally—tap any entry to reuse it.

### 🎨 Themes & Customization
* **6 Solid Themes:** Midnight, Graphite, Daylight, Sage, Blush Paper, Oceanic.
* **8 Gradient Themes:** Aurora, Sunset Glow, Cosmic, Mint Breeze, Lavender Mist, Ember, Deep Sea, Golden Hour.
* **Preferences:** Adjust display text size, shortcut strip visibility, haptic feedback, number grouping, and default layout.

---

## Build Instructions

The bundled Flutter SDK is located in `.tools/flutter` (`Flutter 3.50.4` / `Dart 3.14.4`).

### Windows Executable (Native, Release)
``powershell
& '.tools\flutter\bin\flutter.bat' pub get --offline
& '.tools\flutter\bin\flutter.bat' build windows --release
``
> **Output:** `build\windows\x64\runner\Release\calculator.exe` *(copy `calculator.exe`, `flutter_windows.dll`, and the `data\` folder together).*

### Android APK
*(Requires Android SDK `cmdline-tools` + `platform-tools`)*
``powershell
& '.tools\flutter\bin\flutter.bat' build apk --release
``

### Tests & Static Analysis
``powershell
& '.tools\flutter\bin\flutter.bat' analyze
& '.tools\flutter\bin\flutter.bat' test
``

> **Local Storage:** Settings and history are saved in `calculator_offline.json` inside `%APPDATA%\calculator_offline` (Windows) or `C:\Users\Windows 10/calculator_offline` (Android/Linux/macOS).

---

## Project Layout

| Path | Purpose |
| :--- | :--- |
| `lib/calculator/engine.dart` | Pure Dart expression parser, shortcuts, and number formatting |
| `lib/calculator/controller.dart` | Keypad/keyboard state, history callback, and error display |
| `lib/calculator/settings.dart` | Settings/history model and persistence controller |
| `lib/calculator/theme.dart` | Simple & gradient theme catalog and color extension |
| `lib/calculator/link_opener.dart` | Plugin-free external browser launcher |
| `lib/screens/` | Calculator and settings screens |
| `lib/widgets/` | Display, traditional keypad, keyboard layout, and bottom sheets |
| `internal/calc/` | Matching pure-Go offline engine (reference/tests) |
| `test/` | Dart engine, controller, and widget tests |

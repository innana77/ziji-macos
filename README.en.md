# Ziji · 字迹

[简体中文](README.md) · [Download v1.0.0](https://github.com/innana77/ziji-macos/releases/download/v1.0.0/Ziji-1.0.0-arm64.zip) · [Report an issue](https://github.com/innana77/ziji-macos/issues)

Ziji counts keystrokes in the macOS menu bar and estimates how many Chinese characters you typed. Keep your preferred input method. The app uses a Simplified Chinese interface and runs on Apple silicon with macOS 13 or later.

<img src="preview.png" width="360" alt="Sample data showing today's keystrokes, estimated characters, hourly chart and per-app totals">

## Get started

1. Unzip the [release](https://github.com/innana77/ziji-macos/releases/tag/v1.0.0), move **字迹.app** to Applications and open it. The app appears in the menu bar only. The build is ad hoc signed and has not been notarized by Apple. macOS may block it. You can also build locally below.
2. Type for a few seconds, then click the keyboard icon. Use the arrows to browse days or click the date to return to today. Select **看近 7 天** for a rolling week. Calendar weeks start on Monday.
3. Click **暂停统计** to pause. The gear menu lets you adjust the estimate, hide the menu bar number, disable per-app grouping or enable launch at login. Launch at login is off by default.

## How counting works

Ziji samples the system key-down counter about every three seconds and on application switches. Shortcuts, navigation, deletion and Chinese candidate selection contribute to the total. Standalone modifiers and automatic repeats are excluded. Pasting counts only the keystrokes used. Rapid app switches and clock boundaries can shift attribution slightly. Paused and offline periods are skipped.

The default estimate divides the count by 3.5. To calibrate, type a known passage. If 100 characters take 420 keystrokes, set the ratio to 4.2. Adjusting it updates historical estimates while preserving counts.

## Privacy

No network access, Input Monitoring or Accessibility permission is required. Ziji reads an aggregate counter. It never reads individual keys, typed text, clipboard contents or the screen. Counts can include activity in password fields.

Settings, hourly counts and daily per-app totals with app names are stored locally in `~/Library/Application Support/ZijiLocal/stats.json`. Per-app grouping is on by default. Disabling it stops new attributions. Settings lets you open the data folder or erase history.

## Build and test

Install the Xcode Command Line Tools, quit any running copy and run these commands from the repository root.

```sh
zsh build.sh
open 字迹.app
```

Run the counter tests separately.

```sh
mkdir -p build
swiftc Stats.swift Tests.swift -o build/tests
./build/tests
```

[MIT License](LICENSE) · © 2026 innana77

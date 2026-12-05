# Locus Top

A small Mac app that shows [btop](https://github.com/aristocratos/btop) and [htop](https://htop.dev) in their own windows, with their own Dock icon, instead of in a terminal.

- Each tool gets one window. Open them from the chooser or the Window menu: ⌘1 for btop, ⌘2 for htop, ⌘0 for the chooser.
- The windows open at quit come back at the next launch. With none open, the app starts with the chooser.
- Quitting a tool (`q` in either) closes its window. Closing a window stops the tool.
- Settings (⌘,) sets light, dark or system appearance, the font size, and where each program is. With no location set, the app uses the first copy in `/opt/homebrew/bin`, `/usr/local/bin`, `/opt/local/bin` or `/usr/bin`.
- btop runs with its own copy of your btop settings by default, kept in `~/Library/Application Support/Locus Top/btop.conf`, so it can follow the app's light and dark colours without changing btop in your terminal. Settings can switch it to your own `btop.conf` instead.

The tools themselves are not included. Install them with `brew install btop htop`.

## Requirements

macOS 26 or later.

## Building

Open `Locus Top.xcodeproj` in Xcode 27 and run the `Locus Top` scheme. Xcode asks once to trust the SwiftTerm and SwiftLint build plugins.

From the command line:

```
xcodebuild -project "Locus Top.xcodeproj" -scheme "Locus Top" -destination "platform=macOS" -skipPackagePluginValidation build
```

Releases are built and notarized with `Scripts/release.sh`, and updates are delivered with [Sparkle](https://sparkle-project.org). See [Scripts/README.md](Scripts/README.md).

The terminal is [SwiftTerm](https://github.com/migueldeicaza/SwiftTerm).

## License

MIT. See [LICENSE](LICENSE).

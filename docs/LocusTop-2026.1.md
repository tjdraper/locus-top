## 2026.1

The first release of Locus Top: an app dedicated to btop and htop. Requires macOS 26 or later, and btop and/or htop (`brew install btop htop`).

### Added
- A window each for btop and htop. Open them from the chooser or the Window menu: `⌘1` btop, `⌘2` htop, `⌘0` the chooser.
- The windows that were open when you quit come back where you left them at the next launch. With none open, Locus Top starts with the chooser.
- Quitting a tool closes its window, and closing its window quits the tool.
- Follow the system light or dark mode, or choose Light or Dark separate from the system in Settings.
- btop runs with its own copy of your btop settings, so it follows light and dark mode without changing btop in your terminal. Settings can switch it to your own settings if you prefer.
- Finds btop and htop installed with Homebrew or MacPorts. Set a different location in Settings.
- Adjustable font size.
- Automatic updates.

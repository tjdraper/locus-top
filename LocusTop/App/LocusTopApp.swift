import SwiftUI

@main
struct LocusTopApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    private let openWindows = OpenWindowsStore.shared

    var body: some Scene {
        // Declared first so it is the window SwiftUI opens when the Dock icon is clicked with none open.
        Window("Locus Top", id: ChooserView.windowID) {
            ChooserView()
        }
        .windowResizability(.contentSize)
        .keyboardShortcut("0")
        .defaultLaunchBehavior(openWindows.chooserLaunchBehavior)
        .restorationBehavior(.disabled)

        toolWindow(.btop, shortcut: "1", firstPosition: UnitPoint(x: 0.4, y: 0.4))
        toolWindow(.htop, shortcut: "2", firstPosition: UnitPoint(x: 0.6, y: 0.6))

        Settings {
            SettingsView(updates: appDelegate.updates)
        }
        .commands {
            CommandGroup(after: .appInfo) {
                CheckForUpdatesButton(updates: appDelegate.updates)
            }
        }
    }

    /// macOS's own window restoration is off for every window, because it would reopen windows
    /// alongside the ones `OpenWindowsStore` reopens. `firstPosition` keeps the two tool windows from
    /// opening exactly on top of each other before either has a remembered frame.
    private func toolWindow(_ tool: Tool, shortcut: KeyEquivalent, firstPosition: UnitPoint) -> some Scene {
        Window(tool.displayName, id: tool.windowID) {
            ToolWindowView(tool: tool)
        }
        .defaultSize(width: 960, height: 640)
        .defaultPosition(firstPosition)
        .keyboardShortcut(shortcut)
        .defaultLaunchBehavior(openWindows.launchBehavior(for: tool))
        .restorationBehavior(.disabled)
    }
}

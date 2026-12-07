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

        // One window per session; opening a session that already has a window brings that window forward.
        // macOS's own window restoration is off for every window, because it would reopen windows
        // alongside the ones `OpenWindowsStore` reopens.
        WindowGroup(for: ToolSession.self) { value in
            if let session = value.wrappedValue {
                ToolWindowView(session: session)
            }
        }
        .defaultSize(width: 960, height: 640)
        .defaultLaunchBehavior(.suppressed)
        .restorationBehavior(.disabled)
        .commands {
            CommandGroup(replacing: .newItem) {
                // Every window is opened for a particular tool and place, so File › New Window has nothing
                // to open.
            }
            CommandGroup(before: .windowList) {
                OpenToolCommands()
            }
        }

        Window("", id: WindowReopener.windowID) {
            WindowReopener()
        }
        .windowStyle(.plain)
        .windowResizability(.contentSize)
        .defaultLaunchBehavior(openWindows.reopenerLaunchBehavior)
        .restorationBehavior(.disabled)
        .commandsRemoved()

        Settings {
            SettingsView(updates: appDelegate.updates)
        }
        .commands {
            CommandGroup(after: .appInfo) {
                CheckForUpdatesButton(updates: appDelegate.updates)
            }
        }
    }
}

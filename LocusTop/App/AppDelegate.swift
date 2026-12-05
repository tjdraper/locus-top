import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationWillFinishLaunching(_: Notification) {
        AppearancePreference.saved.apply()
    }

    /// Quitting with no windows open would make every launch show the chooser, so closing the last
    /// window leaves the app running.
    func applicationShouldTerminateAfterLastWindowClosed(_: NSApplication) -> Bool {
        false
    }

    func applicationShouldTerminate(_: NSApplication) -> NSApplication.TerminateReply {
        OpenWindowsStore.shared.appWillQuit()
        return .terminateNow
    }
}

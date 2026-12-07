import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate {
    let updates = UpdateController()

    func applicationWillFinishLaunching(_: Notification) {
        // Tool windows share one window group, which macOS would gather into tabs of a single window.
        NSWindow.allowsAutomaticWindowTabbing = false
        AppearancePreference.saved.apply()
    }

    func applicationDidFinishLaunching(_: Notification) {
        BetaTrackExitWorkflow().offerIfNeeded()
        updates.start()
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

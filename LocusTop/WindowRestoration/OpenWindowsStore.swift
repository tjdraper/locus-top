import SwiftUI

/// Remembers which tool windows are open, so the next launch opens the same ones, or the chooser when
/// there were none.
final class OpenWindowsStore {
    static let shared = OpenWindowsStore()

    private static let key = "OpenToolWindows"
    private let defaults: UserDefaults
    private let openAtLaunch: [ToolSession]
    private var stillToReopen: [ToolSession]
    private var isQuitting = false

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        openAtLaunch = Self.load(from: defaults)
        stillToReopen = openAtLaunch
    }

    var chooserLaunchBehavior: SceneLaunchBehavior {
        openAtLaunch.isEmpty ? .presented : .suppressed
    }

    var reopenerLaunchBehavior: SceneLaunchBehavior {
        openAtLaunch.isEmpty ? .suppressed : .presented
    }

    func takeWindowsToReopen() -> [ToolSession] {
        defer { stillToReopen = [] }
        return stillToReopen
    }

    func windowOpened(_ session: ToolSession) {
        update { open in
            if !open.contains(session) { open.append(session) }
        }
    }

    func windowClosed(_ session: ToolSession) {
        update { $0.removeAll { $0 == session } }
    }

    /// Windows close as the app quits, and those closes must not count as the user closing them.
    func appWillQuit() {
        isQuitting = true
    }

    private func update(_ change: (inout [ToolSession]) -> Void) {
        guard !isQuitting else { return }
        var open = Self.load(from: defaults)
        change(&open)
        defaults.set(open.map(\.id), forKey: Self.key)
    }

    private static func load(from defaults: UserDefaults) -> [ToolSession] {
        (defaults.stringArray(forKey: key) ?? []).compactMap(ToolSession.init(id:))
    }
}

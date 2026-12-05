import SwiftUI

/// Remembers which tool windows are open, so the next launch opens the same ones, or the chooser when
/// there were none.
final class OpenWindowsStore {
    static let shared = OpenWindowsStore()

    private static let key = "OpenToolWindows"
    private let defaults: UserDefaults
    private let openAtLaunch: Set<Tool>
    private var isQuitting = false

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        openAtLaunch = Self.load(from: defaults)
    }

    var chooserLaunchBehavior: SceneLaunchBehavior {
        openAtLaunch.isEmpty ? .presented : .suppressed
    }

    func launchBehavior(for tool: Tool) -> SceneLaunchBehavior {
        openAtLaunch.contains(tool) ? .presented : .suppressed
    }

    func windowOpened(_ tool: Tool) {
        update { $0.insert(tool) }
    }

    func windowClosed(_ tool: Tool) {
        update { $0.remove(tool) }
    }

    /// Windows close as the app quits, and those closes must not count as the user closing them.
    func appWillQuit() {
        isQuitting = true
    }

    private func update(_ change: (inout Set<Tool>) -> Void) {
        guard !isQuitting else { return }
        var open = Self.load(from: defaults)
        change(&open)
        defaults.set(open.map(\.rawValue).sorted(), forKey: Self.key)
    }

    private static func load(from defaults: UserDefaults) -> Set<Tool> {
        Set((defaults.stringArray(forKey: key) ?? []).compactMap(Tool.init(rawValue:)))
    }
}

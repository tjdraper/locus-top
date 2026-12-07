import AppKit
import SwiftTerm
import SwiftUI

enum TerminalFont {
    static let sizeKey = "TerminalFontSize"
    static let defaultSize = 13.0

    static func font(ofSize size: Double) -> NSFont {
        .monospacedSystemFont(ofSize: size, weight: .regular)
    }
}

/// Runs one program in a terminal for as long as the view is on screen.
struct TerminalHost: NSViewRepresentable {
    let executablePath: String
    let arguments: [String]
    let fontSize: Double
    let onCleanExit: () -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(onCleanExit: onCleanExit)
    }

    func makeNSView(context: Context) -> ToolTerminalView {
        // Starting at a realistic size rather than zero keeps btop from opening on its
        // "terminal too small" screen before the window lays out.
        let view = ToolTerminalView(frame: NSRect(x: 0, y: 0, width: 960, height: 640))
        view.font = TerminalFont.font(ofSize: fontSize)
        TerminalTheme.matching(view.effectiveAppearance).apply(to: view)
        view.processDelegate = context.coordinator
        view.startProcess(executable: executablePath, args: arguments, environment: Self.environment)
        return view
    }

    func updateNSView(_ view: ToolTerminalView, context: Context) {
        context.coordinator.onCleanExit = onCleanExit
        if view.font.pointSize != fontSize {
            view.font = TerminalFont.font(ofSize: fontSize)
        }
    }

    static func dismantleNSView(_ view: ToolTerminalView, coordinator: Coordinator) {
        coordinator.isDismantled = true
        view.terminate()
    }

    private static var environment: [String] {
        let path = (ToolPathResolver.searchFolders + ["/bin", "/usr/sbin", "/sbin"]).joined(separator: ":")
        // ssh reaches keys held by the SSH agent through SSH_AUTH_SOCK, which SwiftTerm's list leaves out.
        let agent = ProcessInfo.processInfo.environment["SSH_AUTH_SOCK"].map { ["SSH_AUTH_SOCK=\($0)"] } ?? []
        return Terminal.getEnvironmentVariables(termName: "xterm-256color", trueColor: true) + ["PATH=\(path)"] + agent
    }

    final class Coordinator: LocalProcessTerminalViewDelegate {
        var onCleanExit: () -> Void
        var isDismantled = false

        init(onCleanExit: @escaping () -> Void) {
            self.onCleanExit = onCleanExit
        }

        func processTerminated(source: TerminalView, exitCode: Int32?) {
            guard !isDismantled else { return }
            if exitCode == 0 {
                onCleanExit()
            } else {
                // A failed program usually prints why just before it exits, so the window stays
                // open to show it.
                let status = exitCode.map { "status \($0)" } ?? "a signal"
                source.feed(text: "\r\n[Exited with \(status). Close the window or press ⌘W.]\r\n")
            }
        }

        func sizeChanged(source _: LocalProcessTerminalView, newCols _: Int, newRows _: Int) {
            // The terminal fits itself to the window, so the window has nothing to adjust.
        }

        func setTerminalTitle(source _: LocalProcessTerminalView, title _: String) {
            // The window keeps the tool's name as its title.
        }

        func hostCurrentDirectoryUpdate(source _: TerminalView, directory _: String?) {
            // Neither tool works in a directory.
        }
    }
}

final class ToolTerminalView: LocalProcessTerminalView {
    /// SwiftUI does not focus an AppKit view on its own, and without focus the tool gets no keys.
    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        window?.makeFirstResponder(self)
    }

    override func viewDidChangeEffectiveAppearance() {
        super.viewDidChangeEffectiveAppearance()
        TerminalTheme.matching(effectiveAppearance).apply(to: self)
    }
}

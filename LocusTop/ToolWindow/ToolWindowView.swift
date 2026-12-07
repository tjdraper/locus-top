import SwiftUI

struct ToolWindowView: View {
    let session: ToolSession

    @AppStorage private var configuredPath: String
    @AppStorage(TerminalFont.sizeKey) private var fontSize = TerminalFont.defaultSize
    @AppStorage(BtopSettingsSource.defaultsKey) private var btopSettings = BtopSettingsSource.locusTop
    @State private var resolution: ToolPathResolution?
    @State private var arguments: [String] = []
    @Environment(\.dismissWindow) private var dismissWindow

    init(session: ToolSession) {
        self.session = session
        _configuredPath = AppStorage(wrappedValue: "", session.tool.pathDefaultsKey)
    }

    var body: some View {
        Group {
            switch resolution {
            case .found(let path):
                TerminalHost(executablePath: path, arguments: arguments, fontSize: fontSize) {
                    dismissWindow()
                }
                // Changing the program or its settings in Settings restarts it in place.
                .id([path] + arguments)
            case .configuredPathMissing(let path):
                ToolMissingView(tool: session.tool, detail: "Nothing runnable is at \(path).", retry: resolve)
            case .notFound:
                ToolMissingView(
                    tool: session.tool,
                    detail: "Install it with Homebrew (brew install \(session.tool.executableName)), or set its location in Settings.",
                    retry: resolve
                )
            case nil:
                Color.clear
            }
        }
        .frame(minWidth: 480, minHeight: 300)
        .navigationTitle(session.title)
        .background(RememberedWindowFrame(name: session.id))
        .task(id: [configuredPath, btopSettings.rawValue]) { resolve() }
        .onAppear { OpenWindowsStore.shared.windowOpened(session) }
        .onDisappear { OpenWindowsStore.shared.windowClosed(session) }
    }

    private func resolve() {
        if let host = session.host {
            arguments = RemoteLaunchCommand.arguments(
                tool: session.tool,
                host: host,
                usesLocusTopBtopConfig: btopSettings == .locusTop
            )
            resolution = .found(RemoteLaunchCommand.sshPath)
        } else {
            arguments = session.tool == .btop ? btopSettings.arguments() : []
            resolution = ToolPathResolver().resolve(
                executableName: session.tool.executableName,
                configuredPath: configuredPath
            )
        }
    }
}

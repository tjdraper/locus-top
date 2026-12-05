import SwiftUI

struct ToolWindowView: View {
    let tool: Tool

    @AppStorage private var configuredPath: String
    @AppStorage(TerminalFont.sizeKey) private var fontSize = TerminalFont.defaultSize
    @AppStorage(BtopSettingsSource.defaultsKey) private var btopSettings = BtopSettingsSource.locusTop
    @State private var resolution: ToolPathResolution?
    @State private var arguments: [String] = []
    @Environment(\.dismissWindow) private var dismissWindow

    init(tool: Tool) {
        self.tool = tool
        _configuredPath = AppStorage(wrappedValue: "", tool.pathDefaultsKey)
    }

    var body: some View {
        Group {
            switch resolution {
            case .found(let path):
                TerminalHost(executablePath: path, arguments: arguments, fontSize: fontSize) {
                    dismissWindow(id: tool.windowID)
                }
                // Changing the program or its settings in Settings restarts it in place.
                .id([path] + arguments)
            case .configuredPathMissing(let path):
                ToolMissingView(tool: tool, detail: "Nothing runnable is at \(path).", retry: resolve)
            case .notFound:
                ToolMissingView(
                    tool: tool,
                    detail: "Install it with Homebrew (brew install \(tool.executableName)), or set its location in Settings.",
                    retry: resolve
                )
            case nil:
                Color.clear
            }
        }
        .frame(minWidth: 480, minHeight: 300)
        .background(RememberedWindowFrame(name: tool.windowID))
        .task(id: [configuredPath, btopSettings.rawValue]) { resolve() }
        .onAppear { OpenWindowsStore.shared.windowOpened(tool) }
        .onDisappear { OpenWindowsStore.shared.windowClosed(tool) }
    }

    private func resolve() {
        arguments = tool == .btop ? btopSettings.arguments() : []
        resolution = ToolPathResolver().resolve(executableName: tool.executableName, configuredPath: configuredPath)
    }
}

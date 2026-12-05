import SwiftUI

struct ToolWindowView: View {
    let tool: Tool

    @AppStorage private var configuredPath: String
    @AppStorage(TerminalFont.sizeKey) private var fontSize = TerminalFont.defaultSize
    @State private var resolution: ToolPathResolution?
    @Environment(\.dismissWindow) private var dismissWindow

    init(tool: Tool) {
        self.tool = tool
        _configuredPath = AppStorage(wrappedValue: "", tool.pathDefaultsKey)
    }

    var body: some View {
        Group {
            switch resolution {
            case .found(let path):
                TerminalHost(executablePath: path, fontSize: fontSize) {
                    dismissWindow(id: tool.windowID)
                }
                // Changing the path in Settings starts the new program in place of the old one.
                .id(path)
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
        .task(id: configuredPath) { resolve() }
        .onAppear { OpenWindowsStore.shared.windowOpened(tool) }
        .onDisappear { OpenWindowsStore.shared.windowClosed(tool) }
    }

    private func resolve() {
        resolution = ToolPathResolver().resolve(executableName: tool.executableName, configuredPath: configuredPath)
    }
}

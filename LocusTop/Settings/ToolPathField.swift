import AppKit
import SwiftUI

struct ToolPathField: View {
    let tool: Tool

    @AppStorage private var configuredPath: String
    /// Edits are held here until Return or leaving the field, so an open tool window does not restart
    /// on every keystroke.
    @State private var draft = ""
    @FocusState private var isFocused: Bool

    init(tool: Tool) {
        self.tool = tool
        _configuredPath = AppStorage(wrappedValue: "", tool.pathDefaultsKey)
    }

    var body: some View {
        LabeledContent(tool.displayName) {
            HStack {
                TextField(tool.displayName, text: $draft, prompt: Text(defaultLocation))
                    .labelsHidden()
                    .focused($isFocused)
                    .onSubmit(commit)
                Button("Choose…", action: choose)
                    .accessibilityLabel("Choose \(tool.displayName) program")
            }
        }
        .onAppear { draft = configuredPath }
        .onChange(of: isFocused) { _, focused in
            if !focused { commit() }
        }
        .onDisappear(perform: commit)
    }

    private var defaultLocation: String {
        if case .found(let path) = ToolPathResolver().resolve(executableName: tool.executableName, configuredPath: "") {
            return path
        }
        return "Not installed"
    }

    private func commit() {
        configuredPath = draft
    }

    private func choose() {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = false
        panel.message = "Choose the \(tool.displayName) program"
        panel.directoryURL = URL(filePath: ToolPathResolver.searchFolders[0])
        guard panel.runModal() == .OK, let url = panel.url else { return }
        draft = url.path(percentEncoded: false)
        commit()
    }
}

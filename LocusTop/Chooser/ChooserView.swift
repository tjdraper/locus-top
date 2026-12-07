import SwiftUI

struct ChooserView: View {
    static let windowID = "chooser"

    @AppStorage(SSHHostList.defaultsKey) private var hostList = SSHHostList()
    @AppStorage("ChooserHost") private var chosenHost = ""
    @Environment(\.openWindow) private var openWindow
    @Environment(\.dismissWindow) private var dismissWindow
    @Environment(\.openSettings) private var openSettings

    var body: some View {
        VStack(spacing: 16) {
            HStack(spacing: 16) {
                ForEach(Tool.allCases) { tool in
                    Button {
                        openWindow(value: ToolSession(tool: tool, host: host))
                        dismissWindow(id: Self.windowID)
                    } label: {
                        ToolChoiceLabel(tool: tool)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(tool.displayName)
                    .accessibilityHint(tool.summary)
                }
            }
            HStack {
                Picker("Run on", selection: hostSelection) {
                    Text("This Mac").tag("")
                    ForEach(hostList.hosts, id: \.self) { Text($0).tag($0) }
                }
                .fixedSize()
                Button("Edit Hosts…") { openSettings() }
            }
        }
        .padding(24)
    }

    /// A host removed in Settings since it was chosen falls back to this Mac.
    private var host: String? {
        hostList.hosts.contains(chosenHost) ? chosenHost : nil
    }

    private var hostSelection: Binding<String> {
        Binding { host ?? "" } set: { chosenHost = $0 }
    }
}

private struct ToolChoiceLabel: View {
    let tool: Tool

    @State private var isHovered = false

    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: tool.symbolName)
                .font(.system(size: 40, weight: .light))
                .foregroundStyle(.tint)
                .frame(height: 48)
            Text(tool.displayName)
                .font(.title2.weight(.semibold))
            Text(tool.summary)
                .font(.callout)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(20)
        .frame(width: 200, height: 180, alignment: .top)
        .background(isHovered ? AnyShapeStyle(.quaternary) : AnyShapeStyle(.quinary), in: .rect(cornerRadius: 12))
        .contentShape(.rect(cornerRadius: 12))
        .onHover { isHovered = $0 }
    }
}

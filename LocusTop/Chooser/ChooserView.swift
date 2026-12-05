import SwiftUI

struct ChooserView: View {
    static let windowID = "chooser"

    @Environment(\.openWindow) private var openWindow
    @Environment(\.dismissWindow) private var dismissWindow

    var body: some View {
        HStack(spacing: 16) {
            ForEach(Tool.allCases) { tool in
                Button {
                    openWindow(id: tool.windowID)
                    dismissWindow(id: Self.windowID)
                } label: {
                    ToolChoiceLabel(tool: tool)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(tool.displayName)
                .accessibilityHint(tool.summary)
            }
        }
        .padding(24)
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

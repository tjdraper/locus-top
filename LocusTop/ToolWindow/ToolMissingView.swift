import SwiftUI

struct ToolMissingView: View {
    let tool: Tool
    let detail: String
    let retry: () -> Void

    @Environment(\.openSettings) private var openSettings

    var body: some View {
        ContentUnavailableView {
            Label("\(tool.displayName) not found", systemImage: "exclamationmark.triangle")
        } description: {
            Text(detail)
        } actions: {
            HStack {
                Button("Open Settings") { openSettings() }
                Button("Try Again", action: retry)
            }
            .fixedSize()
        }
    }
}

import SwiftUI

struct SettingsView: View {
    @AppStorage(TerminalFont.sizeKey) private var fontSize = TerminalFont.defaultSize

    var body: some View {
        Form {
            Section {
                ForEach(Tool.allCases) { tool in
                    ToolPathField(tool: tool)
                }
            } header: {
                Text("Programs")
            } footer: {
                Text("Leave a location empty to use the installed copy, such as the one from Homebrew.")
                    .foregroundStyle(.secondary)
            }

            Section("Text") {
                LabeledContent("Font size") {
                    Stepper(value: $fontSize, in: 9...24, step: 1) {
                        Text("\(Int(fontSize)) pt")
                            .monospacedDigit()
                    }
                }
            }
        }
        .formStyle(.grouped)
        .scrollDisabled(true)
        .frame(width: 520)
        .fixedSize()
    }
}

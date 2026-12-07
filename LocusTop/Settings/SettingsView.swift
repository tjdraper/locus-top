import SwiftUI

struct SettingsView: View {
    let updates: UpdateController

    @AppStorage(TerminalFont.sizeKey) private var fontSize = TerminalFont.defaultSize
    @AppStorage(AppearancePreference.defaultsKey) private var appearance = AppearancePreference.system
    @AppStorage(BtopSettingsSource.defaultsKey) private var btopSettings = BtopSettingsSource.locusTop

    var body: some View {
        Form {
            Section {
                Picker("Appearance", selection: $appearance) {
                    ForEach(AppearancePreference.allCases) { Text($0.title).tag($0) }
                }
                .pickerStyle(.segmented)
                LabeledContent("Font size") {
                    Stepper(value: $fontSize, in: 9...24, step: 1) {
                        Text("\(Int(fontSize)) pt")
                            .monospacedDigit()
                    }
                }
            }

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

            Section {
                Picker("btop settings", selection: $btopSettings) {
                    ForEach(BtopSettingsSource.allCases) { Text($0.title).tag($0) }
                }
                .pickerStyle(.segmented)
            } footer: {
                Text(btopSettingsExplanation)
                    .foregroundStyle(.secondary)
            }

            SSHHostsSettingsSection()

            UpdateSettingsSection(updates: updates)
        }
        .formStyle(.grouped)
        .scrollDisabled(true)
        .frame(width: 520)
        .fixedSize()
        .onChange(of: appearance) { _, preference in
            preference.apply()
        }
    }

    private var btopSettingsExplanation: String {
        switch btopSettings {
        case .locusTop:
            """
            A copy of your btop settings that takes its colours from Locus Top, so it follows light and \
            dark mode. btop in your terminal is unchanged. On an SSH host, the copy is made from that \
            host's settings.
            """
        case .own:
            """
            The same settings and theme as btop in your terminal on each machine. Changes made in either \
            place apply to both.
            """
        }
    }
}

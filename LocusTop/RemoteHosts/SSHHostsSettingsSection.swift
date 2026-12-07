import SwiftUI

struct SSHHostsSettingsSection: View {
    @AppStorage(SSHHostList.defaultsKey) private var hostList = SSHHostList()
    @State private var draft = ""
    @State private var configAliases: [String] = []

    var body: some View {
        Section {
            ForEach(hostList.hosts, id: \.self) { host in
                LabeledContent(host) {
                    Button("Remove \(host)", systemImage: "minus.circle") {
                        hostList.hosts.removeAll { $0 == host }
                    }
                    .labelStyle(.iconOnly)
                    .buttonStyle(.borderless)
                }
            }
            HStack {
                TextField("New host", text: $draft, prompt: Text("user@host or an alias from ~/.ssh/config"))
                    .labelsHidden()
                    .onSubmit { add(draft) }
                if !suggestions.isEmpty {
                    Menu("From SSH Config") {
                        ForEach(suggestions, id: \.self) { alias in
                            Button(alias) { add(alias) }
                        }
                    }
                    .fixedSize()
                }
                Button("Add") { add(draft) }
                    .disabled(!SSHHostList.isValidDestination(trimmed(draft)))
            }
        } header: {
            Text("SSH hosts")
        } footer: {
            Text("""
            Open btop or htop on these from the chooser or the Window menu. ssh uses your ~/.ssh/config \
            and keys. The host needs the program installed.
            """)
            .foregroundStyle(.secondary)
        }
        .task {
            // ~/.ssh can live in iCloud Drive, where reading it waits for a privacy prompt or a download.
            configAliases = await Task.detached { SSHConfigHosts.inUserConfig() }.value
        }
    }

    private var suggestions: [String] {
        configAliases.filter { !hostList.hosts.contains($0) }
    }

    private func add(_ text: String) {
        let host = trimmed(text)
        guard SSHHostList.isValidDestination(host) else { return }
        if !hostList.hosts.contains(host) {
            hostList.hosts.append(host)
        }
        draft = ""
    }

    private func trimmed(_ text: String) -> String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

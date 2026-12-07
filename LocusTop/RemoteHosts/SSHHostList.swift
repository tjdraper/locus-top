/// The SSH hosts saved in Settings, offered in the chooser and the Window menu. Kept in user defaults
/// one host per line, as `@AppStorage` cannot hold an array.
nonisolated struct SSHHostList: RawRepresentable, Equatable {
    static let defaultsKey = "SSHHosts"

    var hosts: [String]

    init(hosts: [String] = []) {
        self.hosts = hosts
    }

    init(rawValue: String) {
        hosts = rawValue.split(separator: "\n").map(String.init)
    }

    var rawValue: String {
        hosts.joined(separator: "\n")
    }

    /// ssh reads a destination starting with `-` as an option, and whitespace would split one destination
    /// into a destination and a command.
    static func isValidDestination(_ text: String) -> Bool {
        !text.isEmpty && !text.hasPrefix("-") && !text.contains(where: \.isWhitespace)
    }
}

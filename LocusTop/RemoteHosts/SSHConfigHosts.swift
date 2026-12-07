import Foundation

/// The host aliases in `~/.ssh/config`, suggested when adding a host. Patterns such as `*.example.com`
/// name no single host, so they are left out. Files pulled in with `Include` are not read.
nonisolated enum SSHConfigHosts {
    static func inUserConfig() -> [String] {
        let url = FileManager.default.homeDirectoryForCurrentUser.appending(path: ".ssh/config")
        return aliases(inConfig: (try? String(contentsOf: url, encoding: .utf8)) ?? "")
    }

    static func aliases(inConfig text: String) -> [String] {
        var aliases: [String] = []
        for line in text.split(whereSeparator: \.isNewline) {
            let words = line.split { $0 == " " || $0 == "\t" || $0 == "=" }
            guard let keyword = words.first, keyword.lowercased() == "host" else { continue }
            for word in words.dropFirst() {
                let alias = String(word)
                if !alias.contains(where: { "*?!".contains($0) }), !aliases.contains(alias) {
                    aliases.append(alias)
                }
            }
        }
        return aliases
    }
}

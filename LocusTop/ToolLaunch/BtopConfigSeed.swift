import Foundation

/// Builds the btop config Locus Top runs btop with: the user's own settings, with the two changes that
/// let btop take its colours from the terminal so it follows light and dark mode.
nonisolated enum BtopConfigSeed {
    static let overrides = [
        ("color_theme", "\"TTY\""),
        ("theme_background", "false"),
    ]

    static func config(from userConfig: String?) -> String {
        var lines = (userConfig ?? "").components(separatedBy: "\n")
        for (key, value) in overrides {
            let line = "\(key) = \(value)"
            if let index = lines.firstIndex(where: { isSetting(key, $0) }) {
                lines[index] = line
            } else {
                lines.insert(line, at: 0)
            }
        }
        return lines.joined(separator: "\n")
    }

    private static func isSetting(_ key: String, _ line: String) -> Bool {
        let parts = line.split(separator: "=", maxSplits: 1)
        return parts.count == 2 && parts[0].trimmingCharacters(in: .whitespaces) == key
    }
}

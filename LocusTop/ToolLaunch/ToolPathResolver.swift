import Foundation

nonisolated enum ToolPathResolution: Equatable {
    case found(String)
    /// A path is set in Settings but nothing runnable is there. The search folders are not tried, so a
    /// wrong setting is reported rather than silently replaced by a different copy.
    case configuredPathMissing(String)
    case notFound
}

/// Finds the executable to run for a tool: the path set in Settings when there is one, otherwise the first
/// copy in the folders package managers install to.
nonisolated struct ToolPathResolver {
    /// An app opened from the Dock gets launchd's PATH, which includes none of the package manager folders.
    static let searchFolders = ["/opt/homebrew/bin", "/usr/local/bin", "/opt/local/bin", "/usr/bin"]

    var isExecutable: (String) -> Bool = { FileManager.default.isExecutableFile(atPath: $0) }

    func resolve(executableName: String, configuredPath: String) -> ToolPathResolution {
        let trimmed = configuredPath.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty {
            let expanded = (trimmed as NSString).expandingTildeInPath
            return isExecutable(expanded) ? .found(expanded) : .configuredPathMissing(expanded)
        }

        let candidates = Self.searchFolders.map { "\($0)/\(executableName)" }
        return candidates.first(where: isExecutable).map(ToolPathResolution.found) ?? .notFound
    }
}

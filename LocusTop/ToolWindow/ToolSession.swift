/// One tool running in one place, this Mac or a host reached over SSH. Each session has its own window.
nonisolated struct ToolSession: Codable, Hashable {
    let tool: Tool
    /// An SSH destination as the user typed it, `user@host` or an alias from `~/.ssh/config`.
    /// nil runs the tool on this Mac.
    let host: String?

    static func local(_ tool: Tool) -> ToolSession {
        ToolSession(tool: tool, host: nil)
    }

    init(tool: Tool, host: String?) {
        self.tool = tool
        self.host = host
    }

    /// The reverse of `id`.
    init?(id: String) {
        let parts = id.split(separator: "@", maxSplits: 1, omittingEmptySubsequences: false)
        guard let tool = Tool(rawValue: String(parts[0])) else { return nil }
        if parts.count == 2 {
            guard !parts[1].isEmpty else { return nil }
            self.init(tool: tool, host: String(parts[1]))
        } else {
            self.init(tool: tool, host: nil)
        }
    }

    var title: String {
        "\(tool.displayName) — \(host ?? "local")"
    }

    /// Names the session in the saved list of open windows and in saved window frames. A local session's
    /// ID is the tool's name alone, which is what versions without SSH saved, so their windows carry over.
    var id: String {
        host.map { "\(tool.rawValue)@\($0)" } ?? tool.rawValue
    }
}

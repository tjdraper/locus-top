import Foundation

/// Which btop config file Locus Top runs btop with.
enum BtopSettingsSource: String, CaseIterable, Identifiable {
    /// A copy made for Locus Top, so btop follows Locus Top's light and dark colours without changing
    /// how btop looks in the user's terminal.
    case locusTop
    case own

    static let defaultsKey = "BtopSettingsSource"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .locusTop: "Locus Top's"
        case .own: "Your own"
        }
    }

    /// The extra command line arguments btop is started with.
    func arguments() -> [String] {
        guard self == .locusTop, let path = Self.preparedLocusTopConfig() else { return [] }
        return ["--config", path]
    }

    /// Where btop keeps its own config, the same place btop looks without `--config`.
    static var userConfigURL: URL {
        let environment = ProcessInfo.processInfo.environment
        let base = environment["XDG_CONFIG_HOME"].map { URL(filePath: $0) }
            ?? FileManager.default.homeDirectoryForCurrentUser.appending(path: ".config")
        return base.appending(path: "btop/btop.conf")
    }

    static var locusTopConfigURL: URL {
        URL.applicationSupportDirectory.appending(path: "Locus Top/btop.conf")
    }

    /// Written once, from the user's config at that moment. After that btop saves its own changes there,
    /// so settings changed inside btop in Locus Top are kept.
    private static func preparedLocusTopConfig() -> String? {
        let url = locusTopConfigURL
        if !FileManager.default.fileExists(atPath: url.path(percentEncoded: false)) {
            let userConfig = try? String(contentsOf: userConfigURL, encoding: .utf8)
            do {
                try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
                try BtopConfigSeed.config(from: userConfig).write(to: url, atomically: true, encoding: .utf8)
            } catch {
                // Falling back to the user's own config keeps btop running, only in its own colours.
                return nil
            }
        }
        return url.path(percentEncoded: false)
    }
}

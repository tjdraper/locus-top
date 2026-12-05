nonisolated enum Tool: String, CaseIterable, Identifiable {
    case btop
    case htop

    var id: String { rawValue }
    var executableName: String { rawValue }
    var windowID: String { rawValue }
    var displayName: String { rawValue }
    var pathDefaultsKey: String { "\(rawValue)Path" }

    var symbolName: String {
        switch self {
        case .btop: "gauge.with.dots.needle.67percent"
        case .htop: "list.bullet.rectangle"
        }
    }

    var summary: String {
        switch self {
        case .btop: "Graphs of CPU, memory, disks, network and processes"
        case .htop: "A sortable list of running processes"
        }
    }
}

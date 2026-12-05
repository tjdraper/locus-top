import Foundation
import Testing

struct ToolPathResolverTests {
    @Test
    func anEmptySettingFindsTheFirstInstalledCopy() {
        // Arrange
        let resolver = ToolPathResolver(isExecutable: { ["/usr/local/bin/btop", "/usr/bin/btop"].contains($0) })

        // Act
        let resolution = resolver.resolve(executableName: "btop", configuredPath: "  ")

        // Assert
        #expect(resolution == .found("/usr/local/bin/btop"))
    }

    @Test
    func aConfiguredPathWinsOverAnInstalledCopy() {
        // Arrange
        let resolver = ToolPathResolver(isExecutable: { ["/opt/homebrew/bin/htop", "/Users/me/bin/htop"].contains($0) })

        // Act
        let resolution = resolver.resolve(executableName: "htop", configuredPath: "/Users/me/bin/htop")

        // Assert
        #expect(resolution == .found("/Users/me/bin/htop"))
    }

    @Test
    func aMissingConfiguredPathIsReportedRatherThanReplaced() {
        // Arrange
        let resolver = ToolPathResolver(isExecutable: { $0 == "/opt/homebrew/bin/btop" })

        // Act
        let resolution = resolver.resolve(executableName: "btop", configuredPath: "/nowhere/btop")

        // Assert
        #expect(resolution == .configuredPathMissing("/nowhere/btop"))
    }

    @Test
    func aConfiguredPathExpandsTheHomeFolder() {
        // Arrange
        let expanded = NSHomeDirectory() + "/bin/btop"
        let resolver = ToolPathResolver(isExecutable: { $0 == expanded })

        // Act
        let resolution = resolver.resolve(executableName: "btop", configuredPath: "~/bin/btop")

        // Assert
        #expect(resolution == .found(expanded))
    }

    @Test
    func nothingInstalledIsNotFound() {
        // Arrange
        let resolver = ToolPathResolver(isExecutable: { _ in false })

        // Act
        let resolution = resolver.resolve(executableName: "htop", configuredPath: "")

        // Assert
        #expect(resolution == .notFound)
    }
}

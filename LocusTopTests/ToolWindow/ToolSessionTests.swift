import Testing

struct ToolSessionTests {
    @Test
    func windowsSavedBeforeSSHComeBackAsLocalSessions() {
        // Act
        let sessions = ["btop", "htop"].compactMap(ToolSession.init(id:))

        // Assert
        #expect(sessions == [.local(.btop), .local(.htop)])
        #expect(sessions.map(\.id) == ["btop", "htop"])
    }

    @Test
    func aHostWithAUserNameSurvivesSavingAndLoading() {
        // Arrange
        let session = ToolSession(tool: .htop, host: "tj@nas.local")

        // Act
        let loaded = ToolSession(id: session.id)

        // Assert
        #expect(loaded == session)
    }

    @Test
    func unreadableSavedWindowsAreSkipped() {
        // Act
        let sessions = ["top", "btop@", ""].compactMap(ToolSession.init(id:))

        // Assert
        #expect(sessions.isEmpty)
    }

    @Test
    func titlesNameTheToolAndWhereItRuns() {
        #expect(ToolSession.local(.btop).title == "btop — local")
        #expect(ToolSession(tool: .htop, host: "tj@nas").title == "htop — tj@nas")
    }
}

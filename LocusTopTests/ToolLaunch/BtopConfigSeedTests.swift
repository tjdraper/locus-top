import Testing

struct BtopConfigSeedTests {
    @Test
    func theUsersSettingsAreKeptAndOnlyTheColoursChange() {
        // Arrange
        let userConfig = """
        #* Name of a theme
        color_theme = "Default"
        theme_background = true
        update_ms = 1000
        shown_boxes = "cpu mem"
        """

        // Act
        let config = BtopConfigSeed.config(from: userConfig)

        // Assert
        #expect(config == """
        #* Name of a theme
        color_theme = "TTY"
        theme_background = false
        update_ms = 1000
        shown_boxes = "cpu mem"
        """)
    }

    @Test
    func aSettingNamedInACommentOrAnotherKeyIsLeftAlone() {
        // Arrange
        let userConfig = """
        #* set theme_background = False for transparency
        theme_background_extra = true
        """

        // Act
        let config = BtopConfigSeed.config(from: userConfig)

        // Assert
        #expect(config.contains("#* set theme_background = False for transparency"))
        #expect(config.contains("theme_background_extra = true"))
        #expect(config.contains("theme_background = false\n"))
    }

    @Test
    func withNoUserConfigOnlyTheColourSettingsAreWritten() {
        // Act
        let config = BtopConfigSeed.config(from: nil)

        // Assert
        #expect(config.contains("color_theme = \"TTY\""))
        #expect(config.contains("theme_background = false"))
    }
}

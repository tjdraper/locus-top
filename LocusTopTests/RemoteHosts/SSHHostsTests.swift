import Testing

struct SSHHostsTests {
    @Test
    func configAliasesSkipPatternsAndRepeats() {
        // Arrange
        let config = """
        # Host commented
        Host nas media
          HostName 192.168.1.20
        host=pi
        Host *.example.com !bastion
        Match host nas
        Host nas
        """

        // Act
        let aliases = SSHConfigHosts.aliases(inConfig: config)

        // Assert
        #expect(aliases == ["nas", "media", "pi"])
    }

    @Test
    func destinationsSSHWouldReadAsOptionsOrCommandsAreRefused() {
        #expect(SSHHostList.isValidDestination("tj@nas.local"))
        #expect(!SSHHostList.isValidDestination("-oProxyCommand=touch /tmp/x"))
        #expect(!SSHHostList.isValidDestination("nas reboot"))
        #expect(!SSHHostList.isValidDestination(""))
    }

    @Test
    func theHostComesAfterTheEndOfSSHOptions() throws {
        // Act
        let arguments = RemoteLaunchCommand.arguments(tool: .htop, host: "nas", usesLocusTopBtopConfig: true)

        // Assert
        let hostIndex = try #require(arguments.firstIndex(of: "nas"))
        #expect(arguments[hostIndex - 1] == "--")
        #expect(arguments.last?.hasSuffix("locus-top htop own") == true)
    }
}

/// The ssh command that runs a tool on another Mac or a Linux machine.
nonisolated enum RemoteLaunchCommand {
    static let sshPath = "/usr/bin/ssh"

    static func arguments(tool: Tool, host: String, usesLocusTopBtopConfig: Bool) -> [String] {
        let btopConfig = tool == .btop && usesLocusTopBtopConfig ? "locus-top" : "own"
        return [
            "-t",
            // Without keepalives a dropped connection leaves the window frozen instead of reporting it.
            "-o", "ServerAliveInterval=15",
            "--", host,
            "exec sh -c \(quoted(script)) locus-top \(tool.executableName) \(btopConfig)",
        ]
    }

    /// Runs `$1` with btop's config chosen by `$2`. ssh hands it to the remote account's login shell,
    /// which may be sh, zsh, fish or csh, so it is one line with no backslashes: csh rejects line breaks
    /// inside quotes, and fish reads backslashes inside them.
    ///
    /// The `locus-top` config is a copy of that host's own btop settings with Locus Top's colour changes,
    /// made once like the local copy. btop finds it through `XDG_CONFIG_HOME` because the `--config`
    /// option is missing from the older btop that Linux distributions package.
    static let script: String = {
        let seed = BtopConfigSeed.overrides.map { "echo '\($0.0) = \($0.1)'" }.joined(separator: "; ")
        let overridden = "^[[:space:]]*(\(BtopConfigSeed.overrides.map(\.0).joined(separator: "|")))[[:space:]]*="
        return [
            // A command run over SSH gets a short PATH that leaves out Homebrew, Linuxbrew and Snap.
            #"PATH="$PATH:/opt/homebrew/bin:/usr/local/bin:/opt/local/bin:/home/linuxbrew/.linuxbrew/bin:/snap/bin""#,
            #"command -v "$1" >/dev/null 2>&1 || { echo "$1 is not installed on $(hostname)."; exit 127; }"#,
            #"if [ "$2" = locus-top ]; then dir="${XDG_STATE_HOME:-$HOME/.local/state}/locus-top""#,
            #"if [ ! -f "$dir/btop/btop.conf" ]; then own="${XDG_CONFIG_HOME:-$HOME/.config}/btop/btop.conf""#,
            #"mkdir -p "$dir/btop" && { "# + seed + #"; [ -f "$own" ] && grep -Ev '"# + overridden
                + #"' "$own"; } > "$dir/btop/btop.conf"; fi"#,
            #"XDG_CONFIG_HOME="$dir" exec "$1"; fi"#,
            #"exec "$1""#,
        ].joined(separator: "; ")
    }()

    private static func quoted(_ text: String) -> String {
        "'" + text.replacing("'", with: #"'\''"#) + "'"
    }
}

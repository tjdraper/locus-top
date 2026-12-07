import SwiftUI

/// The Window menu items that open a tool, here or on a saved SSH host. A view of its own so the host
/// submenus follow changes made in Settings.
struct OpenToolCommands: View {
    @AppStorage(SSHHostList.defaultsKey) private var hostList = SSHHostList()
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        Button(ToolSession.local(.btop).title) { openWindow(value: ToolSession.local(.btop)) }
            .keyboardShortcut("1")
        Button(ToolSession.local(.htop).title) { openWindow(value: ToolSession.local(.htop)) }
            .keyboardShortcut("2")
        ForEach(hostList.hosts, id: \.self) { host in
            Menu(host) {
                ForEach(Tool.allCases) { tool in
                    let session = ToolSession(tool: tool, host: host)
                    Button(session.title) { openWindow(value: session) }
                }
            }
        }
        Divider()
    }
}

import SwiftUI

/// The content of an invisible window presented at launch only to reopen the saved tool windows, then
/// close. SwiftUI cannot present windows of a `WindowGroup(for:)` at launch itself, and `openWindow` is
/// only available to views.
struct WindowReopener: View {
    static let windowID = "reopener"

    @Environment(\.openWindow) private var openWindow
    @Environment(\.dismissWindow) private var dismissWindow

    var body: some View {
        Color.clear
            .frame(width: 1, height: 1)
            .onAppear {
                OpenWindowsStore.shared.takeWindowsToReopen().forEach { openWindow(value: $0) }
                dismissWindow(id: Self.windowID)
            }
    }
}

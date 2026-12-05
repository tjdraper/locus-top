import SwiftUI

/// A view of its own so the menu item follows the updater's readiness. Menu commands built inline
/// don't track observable state.
struct CheckForUpdatesButton: View {
    let updates: UpdateController

    var body: some View {
        Button("Check for Updates…", action: updates.checkForUpdates)
            .disabled(!updates.canCheckForUpdates)
    }
}

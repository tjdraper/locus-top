import AppKit
import SwiftUI

/// Puts a window back where it was last left. SwiftUI only remembers window frames as part of its
/// own state restoration, which this app turns off.
struct RememberedWindowFrame: NSViewRepresentable {
    let name: String

    func makeNSView(context _: Context) -> FrameAutosaveView {
        FrameAutosaveView(name: name)
    }

    func updateNSView(_: FrameAutosaveView, context _: Context) {
        // The name never changes for a window.
    }

    final class FrameAutosaveView: NSView {
        private let name: NSWindow.FrameAutosaveName

        init(name: String) {
            self.name = name
            super.init(frame: .zero)
        }

        @available(*, unavailable)
        required init?(coder _: NSCoder) {
            fatalError("init(coder:) is not used")
        }

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            guard let window, window.frameAutosaveName != name else { return }
            window.setFrameUsingName(name)
            window.setFrameAutosaveName(name)
        }
    }
}

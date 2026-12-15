import SwiftUI

@main
struct ClaudeCookApp: App {
    @State private var state = SleepState()
    @State private var animation = MenuAnimation()

    var body: some Scene {
        MenuBarExtra {
            MenuContent(state: state)
        } label: {
            let frames = state.isSleepDisabled ? Mascot.menuCooking : Mascot.menuWaiting
            Image(nsImage: frames[animation.frame])
                .renderingMode(.template)
                .accessibilityLabel(state.isSleepDisabled ? "Sleep disabled" : "Sleep allowed")
        }
        .menuBarExtraStyle(.window)
    }
}

/// Only wake for changes to the silhouette, even when the panel is closed.
@Observable
private final class MenuAnimation {
    private(set) var frame = 0

    init() {
        Task { [weak self] in
            let workspace = NSWorkspace.shared
            while self != nil {
                for (index, milliseconds) in [(0, 1900), (1, 500), (0, 400), (2, 100), (0, 1900)] {
                    self?.frame = workspace.accessibilityDisplayShouldReduceMotion ? 0 : index
                    try await Task.sleep(for: .milliseconds(milliseconds))
                }
            }
        }
    }
}

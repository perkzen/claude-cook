import SwiftUI

@main
struct ClaudeCookApp: App {
    @State private var state = SleepState()

    var body: some Scene {
        MenuBarExtra {
            MenuContent(state: state)
        } label: {
            Image(systemName: state.isSleepDisabled ? "cup.and.heat.waves.fill" : "moon.zzz")
                .accessibilityLabel(state.isSleepDisabled ? "Sleep disabled" : "Sleep allowed")
        }
        .menuBarExtraStyle(.window)
    }
}

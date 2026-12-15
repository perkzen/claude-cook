import SwiftUI

@main
struct LidAwakeApp: App {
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

private struct MenuContent: View {
    let state: SleepState

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Toggle("Stay awake with the lid closed", isOn: Binding(
                get: { state.isSleepDisabled },
                set: { state.setSleepDisabled($0) }
            ))
            .toggleStyle(.switch)

            if state.isSleepDisabled {
                Text("The Mac will not sleep, even on battery. Don't put it in a bag.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            if state.needsPermission {
                Divider()
                Text("Changing this setting needs root. Allow it once and the switch works without a password.")
                    .font(.caption)
                Button("Allow…") { state.installPermission() }
            }

            if let message = state.errorMessage {
                Text(message)
                    .font(.caption)
                    .foregroundStyle(.red)
            }

            Divider()

            Toggle("Launch at login", isOn: Binding(
                get: { state.launchesAtLogin },
                set: { state.setLaunchesAtLogin($0) }
            ))

            Button("Quit Lid Awake") { NSApplication.shared.terminate(nil) }
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(14)
        .frame(width: 280)
        // The setting can change behind the app's back; read it each time the
        // panel opens.
        .onAppear { state.refresh() }
    }
}

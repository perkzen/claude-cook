import SwiftUI

struct MenuContent: View {
    let state: SleepState

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            header

            if state.needsPermission {
                permission
            }

            if let message = state.errorMessage {
                Label(message, systemImage: "exclamationmark.triangle")
                    .font(.callout)
                    .foregroundStyle(.red)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Divider()

            HStack {
                settings

                Spacer()

                Button("Quit") { NSApplication.shared.terminate(nil) }
                    .buttonStyle(.glass)
                    .keyboardShortcut("q")
                    .help("Quit Claude Cook without changing sleep settings")
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(16)
        .frame(width: 336)
        .onAppear { state.refresh() }
    }

    private var header: some View {
        HStack(spacing: 12) {
            PanelMascot(cooking: state.isSleepDisabled)
                .offset(y: -2)
                .frame(width: 72, height: 72)
                .background(Color(red: 1, green: 0.95, blue: 0.85).gradient,
                            in: RoundedRectangle(cornerRadius: 16))
                .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(.black.opacity(0.08)))

            VStack(alignment: .leading, spacing: 4) {
                Text(state.isSleepDisabled ? "Claude cooking" : "Let Claude cook")
                    .font(.system(size: 16, weight: .semibold))
                Text(state.isSleepDisabled ? "with the lid closed" : "Claude sleeps as usual")
                    .font(.subheadline)
                    .foregroundStyle(.primary.opacity(0.74))
            }

            Spacer(minLength: 0)

            Toggle("Stay awake with the lid closed", isOn: Binding(
                get: { state.isSleepDisabled },
                set: { state.setSleepDisabled($0) }
            ))
            .toggleStyle(.switch)
            .labelsHidden()
            .tint(Color(red: 0.84, green: 0.34, blue: 0.20))
        }
    }

    private var settings: some View {
        Menu {
            Toggle("Keep screen on while cooking", isOn: Binding(
                get: { state.keepsScreenOn },
                set: { state.keepsScreenOn = $0 }
            ))
            Toggle("Launch at login", isOn: Binding(
                get: { state.launchesAtLogin },
                set: { state.setLaunchesAtLogin($0) }
            ))
        } label: {
            Label("Settings", systemImage: "gearshape")
        }
        .menuStyle(.button)
        .buttonStyle(.glass)
        .fixedSize()
        .help("Settings")
    }

    private var permission: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Label("One-time approval", systemImage: "lock")
                    .font(.headline)
                Text("Allow Claude Cook to change sleep settings without asking for a password each time.")
                    .font(.callout)
                    .foregroundStyle(.primary.opacity(0.74))
                    .fixedSize(horizontal: false, vertical: true)
            }
            Button("Allow…") { state.installPermission() }
                .buttonStyle(.glassProminent)
        }
        .padding(12)
        .background(.quaternary, in: RoundedRectangle(cornerRadius: 14))
    }
}

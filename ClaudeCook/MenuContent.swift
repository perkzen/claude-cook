import SwiftUI

struct MenuContent: View {
    let state: SleepState

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            header

            if state.isSleepDisabled {
                Label("Your Mac stays awake on battery, even after you quit. Turn this off before packing it.", systemImage: "bag")
                    .font(.callout)
                    .foregroundStyle(.primary.opacity(0.74))
                    .fixedSize(horizontal: false, vertical: true)
            }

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
                Toggle("Launch at login", isOn: Binding(
                    get: { state.launchesAtLogin },
                    set: { state.setLaunchesAtLogin($0) }
                ))
                .toggleStyle(.switch)
                .controlSize(.small)
                .tint(.secondary)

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
                .offset(y: state.isSleepDisabled ? -2 : -4.5)
                .frame(width: 72, height: 72)
                .background(Color(red: 1, green: 0.95, blue: 0.85).gradient,
                            in: RoundedRectangle(cornerRadius: 16))
                .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(.black.opacity(0.08)))

            VStack(alignment: .leading, spacing: 4) {
                Text("Stay awake")
                    .font(.system(size: 16, weight: .semibold))
                Text(state.isSleepDisabled ? "Even with the lid closed" : "Sleeps as usual")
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

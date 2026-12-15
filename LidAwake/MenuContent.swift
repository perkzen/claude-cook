import SwiftUI

struct MenuContent: View {
    let state: SleepState

    var body: some View {
        // One container, so the glass shapes sample the backdrop together and
        // blend where they come close.
        GlassEffectContainer {
            VStack(alignment: .leading, spacing: 12) {
                header

                if state.isSleepDisabled {
                    Text("The Mac will not sleep, even on battery. Don't put it in a bag.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                if state.needsPermission {
                    permission
                }

                if let message = state.errorMessage {
                    Text(message)
                        .font(.caption)
                        .foregroundStyle(.red)
                }

                Divider()

                HStack {
                    Toggle("Launch at login", isOn: Binding(
                        get: { state.launchesAtLogin },
                        set: { state.setLaunchesAtLogin($0) }
                    ))
                    Spacer()
                    Button("Quit") { NSApplication.shared.terminate(nil) }
                        .buttonStyle(.glass)
                }
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(14)
        .frame(width: 300)
        // The setting can change behind the app's back; read it each time the
        // panel opens.
        .onAppear { state.refresh() }
    }

    private var header: some View {
        HStack(spacing: 12) {
            Image(systemName: state.isSleepDisabled ? "cup.and.heat.waves.fill" : "moon.zzz.fill")
                .font(.title2)
                .foregroundStyle(state.isSleepDisabled ? AnyShapeStyle(.white) : AnyShapeStyle(.secondary))
                .frame(width: 44, height: 44)
                // Tinted while awake, so the state reads at a glance.
                .glassEffect(
                    state.isSleepDisabled ? .regular.tint(.accentColor) : .regular,
                    in: .circle
                )

            VStack(alignment: .leading, spacing: 2) {
                Text("Stay awake")
                    .font(.headline)
                Text(state.isSleepDisabled ? "Lid can stay closed" : "Sleeps as usual")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Toggle("Stay awake with the lid closed", isOn: Binding(
                get: { state.isSleepDisabled },
                set: { state.setSleepDisabled($0) }
            ))
            .toggleStyle(.switch)
            .labelsHidden()
        }
    }

    private var permission: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Changing this setting needs root. Allow it once and the switch works without a password.")
                .font(.caption)
            Button("Allow…") { state.installPermission() }
                .buttonStyle(.glassProminent)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassEffect(.regular, in: .rect(cornerRadius: 14))
    }
}

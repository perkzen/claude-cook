import Foundation
import Observation
import ServiceManagement

/// What the menu shows. `isSleepDisabled` is always read back from the system,
/// never remembered: the setting can be changed from a terminal, and it
/// survives reboots.
@Observable
final class SleepState {
    private(set) var isSleepDisabled = false
    private(set) var needsPermission = false
    private(set) var errorMessage: String?
    private(set) var launchesAtLogin = false

    /// Whether the screen stays on too while Claude cooks. `disablesleep`
    /// only stops system sleep, so without this the display still dims.
    var keepsScreenOn = UserDefaults.standard.object(forKey: "keepsScreenOn") as? Bool ?? true {
        didSet {
            UserDefaults.standard.set(keepsScreenOn, forKey: "keepsScreenOn")
            syncCaffeinate()
        }
    }

    /// `-w` ties `caffeinate` to this app: it exits when Claude Cook quits or crashes.
    private var caffeinate: Process?

    init() {
        refresh()
    }

    func refresh() {
        isSleepDisabled = SleepControl.isSleepDisabled()
        launchesAtLogin = SMAppService.mainApp.status == .enabled
        syncCaffeinate()
    }

    private func syncCaffeinate() {
        let wanted = isSleepDisabled && keepsScreenOn
        if wanted, caffeinate?.isRunning != true {
            let process = Process()
            process.executableURL = URL(fileURLWithPath: "/usr/bin/caffeinate")
            process.arguments = ["-d", "-w", String(ProcessInfo.processInfo.processIdentifier)]
            try? process.run()
            caffeinate = process
        } else if !wanted, let process = caffeinate {
            process.terminate()
            caffeinate = nil
        }
    }

    func setSleepDisabled(_ disabled: Bool) {
        perform { () throws(SleepControl.Failure) in
            try SleepControl.setSleepDisabled(disabled)
        }
    }

    func installPermission() {
        perform { () throws(SleepControl.Failure) in
            try SleepControl.installPermission()
        }
        needsPermission = !FileManager.default.fileExists(atPath: SleepControl.sudoersPath)
    }

    func setLaunchesAtLogin(_ enabled: Bool) {
        do {
            if enabled {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
        refresh()
    }

    private func perform(_ action: () throws(SleepControl.Failure) -> Void) {
        do throws(SleepControl.Failure) {
            try action()
            needsPermission = false
            errorMessage = nil
        } catch {
            switch error {
            case .permissionMissing:
                needsPermission = true
                errorMessage = nil
            case .commandFailed(let message):
                errorMessage = message
            }
        }
        refresh()
    }
}

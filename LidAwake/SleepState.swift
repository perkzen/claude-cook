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

    init() {
        refresh()
    }

    func refresh() {
        isSleepDisabled = SleepControl.isSleepDisabled()
        launchesAtLogin = SMAppService.mainApp.status == .enabled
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

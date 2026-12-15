import Foundation

/// The system's `disablesleep` power setting, read and written through `pmset`.
///
/// Writing needs root. The app never asks for a password to toggle: it runs
/// `sudo -n`, which succeeds only once the sudoers rule below is installed.
enum SleepControl {
    static let sudoersPath = "/etc/sudoers.d/claude-cook"

    enum Failure: Error {
        /// `sudo -n` was refused: the sudoers rule is not installed.
        case permissionMissing
        case commandFailed(String)
    }

    /// The rule allows exactly the two commands the app runs, for this user only.
    static var sudoersRule: String {
        "\(NSUserName()) ALL=(root) NOPASSWD: "
            + "/usr/bin/pmset -a disablesleep 0, /usr/bin/pmset -a disablesleep 1"
    }

    static func isSleepDisabled() -> Bool {
        guard let result = try? run("/usr/bin/pmset", ["-g"]) else { return false }
        return parseSleepDisabled(result.output)
    }

    /// `pmset -g` prints a `SleepDisabled 1` row while the setting is on and
    /// leaves the row out entirely while it is off.
    static func parseSleepDisabled(_ pmsetOutput: String) -> Bool {
        pmsetOutput.split(separator: "\n").contains { line in
            let fields = line.split(whereSeparator: \.isWhitespace)
            return fields.first == "SleepDisabled" && fields.last == "1"
        }
    }

    static func setSleepDisabled(_ disabled: Bool) throws(Failure) {
        let result: (status: Int32, output: String)
        do {
            result = try run(
                "/usr/bin/sudo",
                ["-n", "/usr/bin/pmset", "-a", "disablesleep", disabled ? "1" : "0"]
            )
        } catch {
            throw .commandFailed(error.localizedDescription)
        }
        guard result.status == 0 else {
            throw result.output.contains("password")
                ? .permissionMissing
                : .commandFailed(result.output.trimmingCharacters(in: .whitespacesAndNewlines))
        }
    }

    /// Installs the sudoers rule, asking for an administrator password once.
    /// The rule is checked with `visudo` before it lands: a malformed file in
    /// `/etc/sudoers.d` would break `sudo` for the whole machine.
    static func installPermission() throws(Failure) {
        let user = NSUserName()
        let safe = CharacterSet.alphanumerics.union(CharacterSet(charactersIn: "_-."))
        guard !user.isEmpty, user.unicodeScalars.allSatisfy(safe.contains) else {
            throw .commandFailed("The user name “\(user)” can't be written into a sudoers rule.")
        }
        let shell = """
            set -e
            t=$(/usr/bin/mktemp)
            trap '/bin/rm -f "$t"' EXIT
            printf '%s\\n' '\(sudoersRule)' > "$t"
            /usr/sbin/visudo -cf "$t"
            /usr/bin/install -m 0440 -o root -g wheel "$t" \(sudoersPath)
            """
        let escaped = shell
            .replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: "\"", with: "\\\"")
        let script = NSAppleScript(
            source: "do shell script \"\(escaped)\" with administrator privileges"
        )
        var error: NSDictionary?
        script?.executeAndReturnError(&error)
        if let error {
            // -128: the password prompt was cancelled. Not a failure to report.
            if error[NSAppleScript.errorNumber] as? Int == -128 { return }
            throw .commandFailed(
                error[NSAppleScript.errorMessage] as? String ?? "The rule could not be installed."
            )
        }
    }

    private static func run(
        _ executable: String, _ arguments: [String]
    ) throws -> (status: Int32, output: String) {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: executable)
        process.arguments = arguments
        let pipe = Pipe()
        process.standardOutput = pipe
        process.standardError = pipe
        process.standardInput = FileHandle.nullDevice
        try process.run()
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()
        return (process.terminationStatus, String(decoding: data, as: UTF8.self))
    }
}

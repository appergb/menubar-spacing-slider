import Foundation

/// Reads, writes, and resets per-host global menu bar spacing preferences.
enum DefaultsManager {
    static let defaultSpacing = 16
    static let defaultSelectionPadding = 10

    private static let spacingKey = "NSStatusItemSpacing"
    private static let selectionPaddingKey = "NSStatusItemSelectionPadding"

    @discardableResult
    static func runDefaults(_ args: [String]) -> (status: Int32, output: String) {
        let proc = Process()
        proc.executableURL = URL(fileURLWithPath: "/usr/bin/defaults")
        proc.arguments = args
        let pipe = Pipe()
        proc.standardOutput = pipe
        proc.standardError = pipe
        do {
            try proc.run()
            proc.waitUntilExit()
            let data = pipe.fileHandleForReading.readDataToEndOfFile()
            let output = String(data: data, encoding: .utf8)?
                .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            return (proc.terminationStatus, output)
        } catch {
            return (-1, error.localizedDescription)
        }
    }

    static func readCurrentHostInt(key: String) -> Int? {
        let res = runDefaults(["-currentHost", "read", "-globalDomain", key])
        guard res.status == 0, let val = Int(res.output) else { return nil }
        return val
    }

    static func readSavedSettings() -> (spacing: Int?, selectionPadding: Int?) {
        (
            readCurrentHostInt(key: spacingKey),
            readCurrentHostInt(key: selectionPaddingKey)
        )
    }

    static func writeSpacing(spacing: Int, selectionPadding: Int) {
        _ = runDefaults(["-currentHost", "write", "-globalDomain", spacingKey, "-int", "\(spacing)"])
        _ = runDefaults(["-currentHost", "write", "-globalDomain", selectionPaddingKey, "-int", "\(selectionPadding)"])
    }

    static func resetToDefault() {
        _ = runDefaults(["-currentHost", "delete", "-globalDomain", spacingKey])
        _ = runDefaults(["-currentHost", "delete", "-globalDomain", selectionPaddingKey])
        _ = runDefaults(["delete", "-globalDomain", spacingKey])
        _ = runDefaults(["delete", "-globalDomain", selectionPaddingKey])
    }
}

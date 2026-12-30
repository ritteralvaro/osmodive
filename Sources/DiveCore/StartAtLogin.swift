import Foundation

/// "Start at login": on by default. The default is applied once, so a later "off" from the owner stays.
public enum StartAtLogin {
    public static let appliedKey = "startAtLoginApplied"
    public static let title = "Start at login"
    public static let note = "OsmoDive opens when you log in to this Mac, without its window."
    public static let blockedNote = "macOS has it switched off. Turn it on here, then allow OsmoDive under Login Items."

    /// Only the installed copy signs up. A build in a clone or a test run must not add itself.
    public static func installed(_ bundlePath: String) -> Bool {
        bundlePath.hasSuffix(".app") && bundlePath.hasPrefix("/Applications/")
    }

    public static func applyDefault(bundlePath: String, defaults: UserDefaults = .standard, register: () throws -> Void) {
        guard installed(bundlePath), !defaults.bool(forKey: appliedKey) else { return }
        do {
            try register()
            defaults.set(true, forKey: appliedKey)
        } catch {
            // Not marked as applied, so the next start tries again.
        }
    }
}

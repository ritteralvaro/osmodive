import AppKit
import DiveCore
import ServiceManagement

/// The app as a macOS login item. macOS holds the real state, and the owner can change it in System Settings.
@MainActor enum LoginItem {
    static var available: Bool { drawing || StartAtLogin.installed(Bundle.main.bundlePath) }
    static var isOn: Bool { drawing || SMAppService.mainApp.status == .enabled }
    /// --render-ui draws the switch as a new install has it, and reads nothing from this Mac.
    private static let drawing = CommandLine.arguments.contains { $0.hasPrefix("--render-ui") }
    /// The owner switched it off in System Settings. Only they can switch it back on there.
    static var blocked: Bool { !drawing && SMAppService.mainApp.status == .requiresApproval }

    static func applyDefault() {
        StartAtLogin.applyDefault(bundlePath: Bundle.main.bundlePath) { try SMAppService.mainApp.register() }
    }

    static func set(_ on: Bool) {
        // The owner chose, so the default must not override it at a later start.
        UserDefaults.standard.set(true, forKey: StartAtLogin.appliedKey)
        do {
            if !on { try SMAppService.mainApp.unregister() }
            else if blocked { SMAppService.openSystemSettingsLoginItems() }
            else { try SMAppService.mainApp.register() }
        } catch {
            NSLog("OsmoDive: start at login failed: %@", error.localizedDescription)
            SMAppService.openSystemSettingsLoginItems()
        }
    }

    /// True when macOS opened the app at login. Valid only inside applicationDidFinishLaunching.
    static var launchedAtLogin: Bool {
        guard let event = NSAppleEventManager.shared().currentAppleEvent, event.eventID == kAEOpenApplication else { return false }
        return event.paramDescriptor(forKeyword: keyAEPropData)?.enumCodeValue == keyAELaunchedAsLogInItem
    }
}

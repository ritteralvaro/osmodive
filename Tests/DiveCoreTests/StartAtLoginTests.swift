import XCTest
@testable import DiveCore

final class StartAtLoginTests: XCTestCase {
    private func defaults() -> UserDefaults {
        let name = "StartAtLoginTests-\(UUID().uuidString)"
        let d = UserDefaults(suiteName: name)!
        addTeardownBlock { d.removePersistentDomain(forName: name) }
        return d
    }

    func testDefaultRegistersOnceForTheInstalledApp() {
        let d = defaults()
        var calls = 0
        for _ in 0..<3 { StartAtLogin.applyDefault(bundlePath: "/Applications/OsmoDive.app", defaults: d) { calls += 1 } }
        XCTAssertEqual(calls, 1)
    }

    func testABuildOutsideApplicationsDoesNotRegister() {
        var calls = 0
        StartAtLogin.applyDefault(bundlePath: "/Users/me/osmodive/.build/OsmoDive.app", defaults: defaults()) { calls += 1 }
        StartAtLogin.applyDefault(bundlePath: "/Applications/Dive", defaults: defaults()) { calls += 1 }
        XCTAssertEqual(calls, 0)
    }

    func testAFailureIsTriedAgain() {
        struct Refused: Error {}
        let d = defaults()
        var calls = 0
        for _ in 0..<2 { StartAtLogin.applyDefault(bundlePath: "/Applications/OsmoDive.app", defaults: d) { calls += 1; throw Refused() } }
        XCTAssertEqual(calls, 2)
    }

    func testNoWindowAtLoginUnlessAccessibilityIsMissing() {
        XCTAssertFalse(MenuBarOnly.windowAtStart(on: false, trusted: true, atLogin: true))
        XCTAssertTrue(MenuBarOnly.windowAtStart(on: false, trusted: false, atLogin: true))
        XCTAssertTrue(MenuBarOnly.windowAtStart(on: false, trusted: true))
    }
}

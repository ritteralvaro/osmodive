import Foundation
import Testing
@testable import DiveCore

private func file() -> URL { FileManager.default.temporaryDirectory.appendingPathComponent("osmodive-marker-\(UUID().uuidString)") }

@Test func markerFirstRunIsCleanAndNormalQuitLeavesNothing() {
    let url = file()
    let run = CrashMarker(url: url, pid: 100, alive: { _ in false })
    #expect(run.begin() == .clean)
    #expect(FileManager.default.fileExists(atPath: url.path))
    run.end()
    #expect(!FileManager.default.fileExists(atPath: url.path))
    #expect(CrashMarker(url: url, pid: 101, alive: { _ in false }).begin() == .clean)
}

@Test func markerLeftByADeadRunIsUnclean() {
    let url = file()
    _ = CrashMarker(url: url, pid: 100, alive: { _ in false }).begin()
    #expect(CrashMarker(url: url, pid: 101, alive: { _ in false }).begin() == .unclean)
}

@Test func markerOfARunningCopyIsNotACrashAndIsNotTaken() {
    let url = file()
    _ = CrashMarker(url: url, pid: 100, alive: { _ in false }).begin()
    let second = CrashMarker(url: url, pid: 101, alive: { $0 == 100 })
    #expect(second.begin() == .otherRunning)
    // The second copy neither rewrites nor removes the first one's file.
    second.end()
    #expect((try? String(contentsOf: url, encoding: .utf8))?.hasPrefix("100") == true)
}

@Test func markerFromAnOlderBuildWithNoProcessIdCountsAsUnclean() throws {
    let url = file()
    try Data().write(to: url)
    #expect(CrashMarker(url: url, pid: 101, alive: { _ in true }).begin() == .unclean)
}

@Test func markerDiscardRemovesAnyFileAndThisProcessIsSeenAlive() {
    let url = file()
    _ = CrashMarker(url: url, pid: 100, alive: { _ in false }).begin()
    CrashMarker(url: url, pid: 101, alive: { _ in false }).discard()
    #expect(!FileManager.default.fileExists(atPath: url.path))
    #expect(CrashMarker.sameAppRunning(getpid()))
    #expect(!CrashMarker.sameAppRunning(0))
}

import Foundation
import Testing
@testable import DiveCore

/// Every line and the error a brain gave, with the error itself so its code can be checked. Gives up after `most` seconds.
private func run(_ brain: Brain, most: Double = 10) async -> (lines: [String], error: Error?, timedOut: Bool) {
    let work = Task { () -> ([String], Error?) in
        var lines: [String] = []
        do { for try await l in brain.lines(for: "hi") { lines.append(l) }; return (lines, nil) } catch { return (lines, error) }
    }
    let began = Date()
    let clock = Task { try? await Task.sleep(for: .seconds(most)); work.cancel() }
    let (lines, error) = await work.value
    clock.cancel()
    // A cancelled stream may end without an error, so the clock says whether it gave up.
    return (lines, error, Date().timeIntervalSince(began) >= most - 0.05)
}

// MARK: the error_code property

@Test func errorCodeIsOnlyAFixedWord() throws {
    #expect(Analytics.events["osmodive_task"]?.contains("error_code") == true)
    #expect(Analytics.clean("error_code", "claude_signed_out") as? String == "claude_signed_out")
    // A message, a path, a made-up word or anything from the owner never passes, even when it looks like a code.
    for bad: Any in ["Claude: Please run /login", "/Users/someone", "send_anna_a_message", "CLAUDE_SIGNED_OUT", "", 3] {
        #expect(Analytics.clean("error_code", bad) == nil, "\(bad)")
    }
    let p = try #require(Analytics.payload("osmodive_task", ["outcome": "failed", "error_kind": "BrainError", "error_code": "codex_limit"],
                                           installID: "i", platform: "macos", version: "1"))
    #expect((p["properties"] as? [String: Any])?["error_code"] as? String == "codex_limit")
    // Only the task event carries it.
    let e = try #require(Analytics.payload("osmodive_error", ["error_type": "x", "error_code": "codex_limit"], installID: "i", platform: "macos", version: "1"))
    #expect((e["properties"] as? [String: Any])?["error_code"] == nil)
    for code in Analytics.errorCodes {
        #expect(code.count <= 40 && code.allSatisfy { $0.isASCII && ($0.isLowercase || $0.isNumber || $0 == "_") }, "\(code)")
    }
}

@Test func errorCodeComesFromTheError() {
    #expect(Analytics.errorCode(BrainError("Claude: whatever the server said", code: "claude_error")) == "claude_error")
    #expect(Analytics.errorCode(BrainError("no code given")) == "brain_other")
    #expect(Analytics.errorCode(ModelRejected(model: "gpt-x")) == "model_rejected")
    #expect(Analytics.errorCode(AnthropicSession.Busy()) == "api_busy")
    // A code outside the list is never sent.
    #expect(Analytics.errorCode(BrainError("x", code: "made_up")) == nil)
    #expect(Analytics.errorCode(CancellationError()) == nil)
}

/// Every code written at a throw site, on both platforms, is in the list, and both lists are the same.
@Test func everyThrownCodeIsListedOnBothPlatforms() throws {
    let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
    func files(_ dir: String, _ ext: String) -> [URL] {
        let e = FileManager.default.enumerator(at: root.appendingPathComponent(dir), includingPropertiesForKeys: nil)
        return (e?.allObjects as? [URL] ?? []).filter { $0.pathExtension == ext && !$0.path.contains("/obj/") && !$0.path.contains("/bin/") }
    }
    func found(_ pattern: String, in urls: [URL]) throws -> Set<String> {
        let rx = try NSRegularExpression(pattern: pattern)
        var out = Set<String>()
        for url in urls {
            let text = try String(contentsOf: url, encoding: .utf8)
            for m in rx.matches(in: text, range: NSRange(text.startIndex..., in: text)) {
                for i in 1..<m.numberOfRanges { if let r = Range(m.range(at: i), in: text) { out.insert(String(text[r])) } }
            }
        }
        return out
    }
    let thrown = #"code: (?:[^"\n]*\? )?"([a-z_]+)"(?: : "([a-z_]+)")?"#
    let swift = try found(thrown, in: files("Sources", "swift")), cs = try found(thrown, in: files("windows/src", "cs"))
    #expect(swift.count > 40)
    #expect(swift.subtracting(Analytics.errorCodes).isEmpty, "\(swift.subtracting(Analytics.errorCodes))")
    #expect(cs.count > 20)
    #expect(cs.subtracting(Analytics.errorCodes).isEmpty, "\(cs.subtracting(Analytics.errorCodes))")
    let list = try String(contentsOf: root.appendingPathComponent("windows/src/OsmoDive.Core/Analytics.cs"), encoding: .utf8)
    guard let start = list.range(of: "ErrorCodes = new HashSet<string>(StringComparer.Ordinal)"), let end = list.range(of: "};", range: start.upperBound..<list.endIndex) else {
        Issue.record("ErrorCodes not found in Analytics.cs"); return
    }
    let windows = Set(list[start.upperBound..<end.lowerBound].split(separator: "\"").enumerated().filter { $0.offset % 2 == 1 }.map { String($0.element) })
    #expect(windows == Analytics.errorCodes, "only Mac: \(Analytics.errorCodes.subtracting(windows)), only Windows: \(windows.subtracting(Analytics.errorCodes))")
}

// MARK: Claude Code

@Test func claudeFailuresSayWhatToDo() {
    for signedOut in ["Please run /login to sign in again.", "Invalid API key · Please run /login", "OAuth token has been revoked",
                      #"API Error: 401 {"type":"error","error":{"type":"authentication_error","message":"invalid x-api-key"}}"#, "Not logged in · Please run /login"] {
        let e = ClaudeSession.failure(signedOut)
        #expect(e.code == "claude_signed_out", "\(signedOut)"); #expect(!e.canRetry)
        #expect(e.localizedDescription.contains("/login"))
    }
    for used in ["You've hit your session limit · resets 5pm", "You've hit your monthly spend limit.", "Claude AI usage limit reached|1767000000", "Credit balance is too low"] {
        let e = ClaudeSession.failure(used)
        #expect(e.code == "claude_limit", "\(used)"); #expect(!e.canRetry)
        #expect(e.localizedDescription.contains("another AI model"))
    }
    let busy = ClaudeSession.failure(#"API Error: 529 {"type":"error","error":{"type":"overloaded_error"}}"#)
    #expect(busy.code == "claude_server"); #expect(busy.canRetry)
    let other = ClaudeSession.failure("Something new")
    #expect(other.code == "claude_error"); #expect(other.canRetry); #expect(other.localizedDescription == "Claude: Something new")
}

/// A stand-in for Claude Code. Each start adds a line to `starts`. No account and no network.
private func fakeClaude(_ mode: String) throws -> (path: String, folder: URL) {
    let folder = FileManager.default.temporaryDirectory.appendingPathComponent("claude-\(UUID().uuidString)")
    try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    let path = folder.appendingPathComponent("claude").path
    let script = """
    #!/usr/bin/python3
    import sys, json, os
    here = os.path.dirname(os.path.abspath(__file__))
    open(os.path.join(here, "starts"), "a").write("start\\n")
    signed_in = os.path.exists(os.path.join(here, "signed-in"))
    def send(**m): print(json.dumps(m), flush=True)
    for line in sys.stdin:
        if "\(mode)" == "out" and not signed_in:
            send(type="result", subtype="success", is_error=True, result="Invalid API key · Please run /login"); continue
        send(type="stream_event", event={"type": "message_start"})
        send(type="stream_event", event={"type": "content_block_delta", "delta": {"type": "text_delta", "text": "done\\n"}})
        send(type="result", subtype="success", is_error=False, result="done")
    """
    try script.write(toFile: path, atomically: true, encoding: .utf8)
    try FileManager.default.setAttributes([.posixPermissions: 0o755], ofItemAtPath: path)
    return (path, folder)
}

@Test func claudeSignedOutStopsAtOnceAndASignInIsSeen() async throws {
    let fake = try fakeClaude("out")
    defer { try? FileManager.default.removeItem(at: fake.folder) }
    let s = ClaudeSession(model: "m", quick: true, folder: fake.folder, executable: fake.path)
    defer { s.stop() }
    let r = await run(s)
    let e = try #require(r.error as? BrainError)
    #expect(e.code == "claude_signed_out"); #expect(!e.canRetry); #expect(r.lines.isEmpty)
    // The owner signs in in Terminal. The old process kept the old login, so the next turn gets a new one and works.
    try Data().write(to: fake.folder.appendingPathComponent("signed-in"))
    let again = await run(s)
    #expect(again.error == nil); #expect(again.lines == ["done"])
    let starts = try String(contentsOf: fake.folder.appendingPathComponent("starts"), encoding: .utf8).split(separator: "\n").count
    #expect(starts == 2)
}

@Test func claudeMissingIsNotRetried() async throws {
    let s = ClaudeSession(model: "m", quick: true, folder: FileManager.default.temporaryDirectory, executable: nil)
    guard ClaudeSession.executable() == nil else { return }
    let e = try #require(await run(s).error as? BrainError)
    #expect(e.code == "claude_missing"); #expect(!e.canRetry)
}

// MARK: Codex

private func codex(_ mode: String, stall: Duration? = nil) async throws -> (lines: [String], error: Error?, timedOut: Bool, seconds: Double) {
    let fake = try fakeCodex(mode)
    defer { try? FileManager.default.removeItem(at: fake.folder) }
    let s = CodexSession(model: "", effort: "low", folder: fake.folder, executable: fake.path, stall: stall)
    let began = Date()
    let r = await run(s, most: 12)
    s.stop()
    return (r.lines, r.error, r.timedOut, Date().timeIntervalSince(began))
}

/// Codex ended while the thread was starting. That request was in neither list, so it used to wait forever.
@Test func codexEndingWhileAThreadStartsEndsTheRequest() async throws {
    let r = try await codex("die")
    #expect(!r.timedOut, "the request never ended")
    #expect((r.error as? BrainError)?.code == "codex_exited")
}

/// A thread that takes long to start must still hit the stall limit. The watch used to stop after one second.
/// No time bound: the time includes starting the fake Codex, which a busy computer does slowly. Without the watch the
/// thread starts late and the request succeeds, or the run is cut off, so the code alone tells.
@Test func codexStallIsWatchedWhileTheThreadStarts() async throws {
    let r = try await codex("slow", stall: .seconds(2))
    #expect((r.error as? BrainError)?.code == "codex_stalled", "\(String(describing: r.error)) after \(r.seconds) s")
}

@Test func codexLimitsAndSignOutsSayWhatToDo() async throws {
    let used = try await codex("used")
    let u = try #require(used.error as? BrainError)
    #expect(u.code == "codex_limit"); #expect(!u.canRetry); #expect(u.localizedDescription.contains("another AI model"))
    let out = try await codex("unauth")
    let o = try #require(out.error as? BrainError)
    #expect(o.code == "codex_signed_out"); #expect(!o.canRetry); #expect(o.localizedDescription.contains("codex login"))
    let busy = try await codex("busy")
    let b = try #require(busy.error as? BrainError)
    #expect(b.code == "codex_server"); #expect(b.canRetry)
    #expect(CodexSession.info(["codexErrorInfo": ["httpConnectionFailed": ["httpStatusCode": 502]]]) == "httpConnectionFailed")
}

// MARK: API keys and local servers

/// Fails the first `drops` requests per host with a closed kept-alive connection, then answers.
private final class Flaky: URLProtocol, @unchecked Sendable {
    nonisolated(unsafe) static var plan: [String: (drops: Int, status: Int, body: String)] = [:]
    nonisolated(unsafe) static var count: [String: Int] = [:]
    static let lock = NSLock()
    override class func canInit(with _: URLRequest) -> Bool { true }
    override class func canonicalRequest(for r: URLRequest) -> URLRequest { r }
    override func startLoading() {
        let host = request.url!.host!
        Self.lock.lock(); Self.count[host, default: 0] += 1; let n = Self.count[host]!; let p = Self.plan[host]!; Self.lock.unlock()
        if n <= p.drops { return client!.urlProtocol(self, didFailWithError: URLError(.networkConnectionLost)) }
        let answer = HTTPURLResponse(url: request.url!, statusCode: p.status, httpVersion: nil, headerFields: ["Content-Type": "text/event-stream"])!
        client?.urlProtocol(self, didReceive: answer, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: Data(p.body.utf8))
        client?.urlProtocolDidFinishLoading(self)
    }
    override func stopLoading() {}
    static func config(_ host: String, drops: Int, status: Int = 200, body: String) -> URLSessionConfiguration {
        lock.lock(); plan[host] = (drops, status, body); count[host] = 0; lock.unlock()
        let c = URLSessionConfiguration.ephemeral
        c.protocolClasses = [Flaky.self]
        return c
    }
    static func requests(_ host: String) -> Int { lock.lock(); defer { lock.unlock() }; return count[host] ?? 0 }
}

private let openAIDone = "data: {\"choices\":[{\"delta\":{\"content\":\"done\"},\"finish_reason\":\"stop\"}]}\n\ndata: [DONE]\n\n"

@Test func aClosedKeptAliveConnectionGetsOneFreshTry() async throws {
    let server = ServerSession(URL(string: "https://stale.test/v1")!, model: "m", key: "k", local: false, configuration: Flaky.config("stale.test", drops: 1, body: openAIDone))
    let r = await run(server)
    #expect(r.error == nil); #expect(r.lines == ["done"]); #expect(Flaky.requests("stale.test") == 2)
    // Only one: a connection that keeps failing is a real failure, with its own code.
    let dead = ServerSession(URL(string: "https://dead.test/v1")!, model: "m", key: "k", local: false, configuration: Flaky.config("dead.test", drops: 5, body: openAIDone))
    let d = await run(dead)
    #expect((d.error as? BrainError)?.code == "api_connection_failed"); #expect(Flaky.requests("dead.test") == 2)
}

@Test func anthropicClosedConnectionGetsOneFreshTry() async throws {
    let body = "data: {\"type\":\"content_block_delta\",\"delta\":{\"type\":\"text_delta\",\"text\":\"done\"}}\n\n"
        + "data: {\"type\":\"message_delta\",\"delta\":{\"stop_reason\":\"end_turn\"}}\n\ndata: {\"type\":\"message_stop\"}\n\n"
    let s = AnthropicSession(model: "claude-haiku-5-5", key: "k", strong: false, configuration: Flaky.config("api.anthropic.com", drops: 1, body: body))
    let r = await run(s)
    #expect(r.error == nil); #expect(r.lines == ["done"]); #expect(Flaky.requests("api.anthropic.com") == 2)
}

@Test func serverRefusalsAreNotRetried() async throws {
    for (status, code) in [(401, "api_key_rejected"), (402, "api_no_credit"), (404, "api_no_model"), (429, "api_limit")] {
        let host = "refuse\(status).test"
        let s = ServerSession(URL(string: "https://\(host)/v1")!, model: "m", key: "k", local: false, configuration: Flaky.config(host, drops: 0, status: status, body: ""))
        let e = try #require(await run(s).error as? BrainError)
        #expect(e.code == code); #expect(!e.canRetry)
    }
    let s = ServerSession(URL(string: "https://refuse500.test/v1")!, model: "m", key: "k", local: false, configuration: Flaky.config("refuse500.test", drops: 0, status: 500, body: ""))
    let e = try #require(await run(s).error as? BrainError)
    #expect(e.code == "api_http_error"); #expect(e.canRetry)
}

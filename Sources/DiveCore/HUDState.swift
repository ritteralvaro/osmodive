import Foundation

/// What the floating overlay shows, read from the Engine. A value, so the app can draw any state in a test picture.
public struct HUDState: Equatable, Sendable {
    public enum Phase: Equatable, Sendable { case listening, handsFree, working, question, stopped, message }
    public struct Line: Equatable, Identifiable, Sendable {
        public let id: Int, text: String
        public init(id: Int, text: String) { self.id = id; self.text = text }
    }
    public var status: String
    public var question: String?
    public var listening: Bool
    public var handsFree: Bool
    public var running: Bool
    public var rows: [Line]
    /// The short name of the talk shortcut, for the hint.
    public var talkKey: String
    /// The voice reads this line out, so all of it shows.
    public var whole: Bool

    public init(status: String, question: String? = nil, listening: Bool = false, handsFree: Bool = false, running: Bool = false, rows: [Line] = [], talkKey: String = TalkShortcut.standard.short, whole: Bool = false) {
        self.status = status; self.question = question; self.listening = listening; self.handsFree = handsFree; self.running = running; self.rows = rows; self.talkKey = talkKey; self.whole = whole
    }

    /// A question always wins, since it waits for the owner. Then the open key, then work in progress.
    public var phase: Phase {
        if question != nil { return .question }
        if listening { return .listening }
        if running { return .working }
        if status == "Stopped" { return .stopped }
        if handsFree, status.hasPrefix("Hands-free") || status == "Yes?" { return .handsFree }
        return .message
    }

    /// The main line, in the owner's language when it is one of OsmoDive's own. `status` keeps the English one, which the rules here look at.
    /// The bare "Listening" becomes an ellipsis until words arrive.
    public var title: String {
        if phase == .listening { return status == "Listening" ? Lines.say("Listening…") : status }
        if let name = paused { return Lines.say("Hands-free paused: %@ is using the microphone", Lines.say(name)) }
        return Lines.say(status)
    }

    /// The app that has the microphone, from "Hands-free paused: Zoom is using the microphone".
    private var paused: String? {
        let start = "Hands-free paused: ", end = " is using the microphone"
        return phase == .handsFree && status.hasPrefix(start) && status.hasSuffix(end) ? String(status.dropFirst(start.count).dropLast(end.count)) : nil
    }

    /// The main line as the overlay draws it. Replies and work lines are fitted to 15 words; a question and
    /// the owner's own words while listening are never shortened.
    public var shown: String { !whole && (phase == .message || phase == .working) ? fits(title, words: 15) : title }

    /// The small line under the main one. Nil when the main line says it all.
    public var hint: String? {
        switch phase {
        case .listening: status == "Listening" ? Lines.say("Release %@ to send", Lines.say(talkKey)) : nil
        case .handsFree: status.hasPrefix("Hands-free paused") || status.hasPrefix("Hands-free off") ? nil : Lines.say("Say “stop listening” to end")
        default: nil
        }
    }
}

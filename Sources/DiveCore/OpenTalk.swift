import Foundation

/// What to do with words from the always-on microphone, before any model sees them.
public enum OpenTalk: Equatable, Sendable {
    case ignore, stop, off, request

    // The words are in Words, by language. `words` is English plus the language picked under Listening.

    static func key(_ s: String) -> String {
        s.lowercased().unicodeScalars.map { CharacterSet.alphanumerics.contains($0) ? String($0) : " " }.joined().split(separator: " ").joined(separator: " ")
    }

    /// `key` without accents, the form every word list is matched in: "Stůj!" is "stuj".
    public static func plain(_ s: String) -> String { key(Words.fold(s)) }

    /// The text starts with one of `phrases`, as whole words.
    private static func starts(_ k: String, _ phrases: Set<String>) -> Bool {
        phrases.contains { k == $0 || k.hasPrefix($0 + " ") }
    }

    public static func kind(_ text: String, words: Spoken = .current) -> OpenTalk {
        let k = plain(text)
        if k.isEmpty || words.fillers.contains(k) { return .ignore }
        if words.offs.contains(k) { return .off }
        return words.stops.contains(k) ? .stop : .request
    }

    /// How speech recognition writes the name. "Osmo drive" and "Ozmo dive" are the same word misheard.
    /// Czech and Slovak speech can write it as it sounds: "Osmo dajv".
    private static let name = #"(?i)^\s*(?:(?:hey|hi|okay|ok|ahoj|hallo|hej)[, ]+)?(?:(?:osmo|ozmo|asmo|osmos)[\s.,-]*(?:dive|divé|drive|dyve|dives|died|dajv|dajf|dejv)|dive)"#

    /// Only the name, so the request comes next.
    public static func calls(_ text: String) -> Bool { text.range(of: name + #"[\s,.!?:]*$"#, options: .regularExpression) != nil }

    /// The request after Dive's name. Then there is no doubt who the words are for.
    public static func direct(_ text: String) -> String? {
        guard let r = text.range(of: name + #"\b[,.!?: ]+(?=\S)"#, options: .regularExpression) else { return nil }
        let rest = String(text[r.upperBound...])
        // "Dive into the report" is ordinary speech.
        return rest.range(of: #"(?i)^(in|into|deep|deeper|bar|down)\b"#, options: .regularExpression) == nil ? rest : nil
    }

    /// The owner means the thing under the pointer.
    public static func points(_ text: String, words: Spoken = .current) -> Bool {
        let said = " " + plain(text) + " "
        return words.points.contains { said.contains(" " + $0 + " ") } || text.range(of: #"(?i)\b(this|that|these|those|here|there|pointing|looking at)\b"#, options: .regularExpression) != nil
    }

    public enum Pace: Sendable { case faster, slower }
    /// Said while OsmoDive scrolls slowly.
    public static func pace(_ text: String, words: Spoken = .current) -> Pace? {
        let k = plain(text)
        return words.faster.contains(k) ? .faster : words.slower.contains(k) ? .slower : nil
    }

    /// The owner asks something. What is on screen now often has the answer.
    public static func asks(_ text: String, words: Spoken = .current) -> Bool {
        text.trimmingCharacters(in: .whitespacesAndNewlines).hasSuffix("?") || starts(plain(text), words.questions)
    }

    /// The owner is changing the work that is running, such as "no, the other one" or "stop, use Safari instead".
    public static func corrects(_ text: String, words: Spoken = .current) -> Bool {
        if starts(plain(text), words.corrections) { return true }
        return key(text).range(of: #"^((oh|ok|okay|hey|sorry|please|and|but) )*(no|nope|not|stop|wait|hold on|actually|cancel|don t|do not|never mind|nevermind|i mean|i meant|wrong|instead|rather|leave (it|that)|forget (it|that))\b|\binstead\b|\bnot (that|this)( one)?$"#, options: .regularExpression) != nil
    }

    /// The words only make sense after the work that is still running, such as "then send it".
    public static func follows(_ text: String, words: Spoken = .current) -> Bool {
        if starts(plain(text), words.follows) { return true }
        return key(text).range(of: #"^(and then|then|after (that|this)|next|when|once)\b"#, options: .regularExpression) != nil
    }

    /// A bare command word such as "open" still needs its object.
    private static let needsObject: Set<String> = ["open", "close", "search", "play", "type", "write", "click", "send", "find", "show", "make", "create", "set", "go", "switch", "scroll", "select",
                                                   "launch", "start", "quit", "delete", "add", "put", "take", "copy", "paste", "read", "turn", "press", "use", "move", "drag", "tell", "ask",
                                                   "email", "remind", "schedule", "summarize", "please", "could", "would", "where", "how", "why", "who"]
    /// A command that ends on one of these, straight after open, launch, switch to or go to, is whole.
    private static let appNames: Set<String> = ["notes", "safari", "chrome", "spotify", "mail", "slack", "finder", "terminal", "messages", "calendar", "music", "photos", "settings", "maps", "xcode",
                                                "zoom", "discord", "notion", "figma", "preview", "reminders", "whatsapp", "brave", "firefox", "arc", "telegram", "youtube", "gmail"]

    private static func opensApp(_ words: [String]) -> Bool {
        let n = words.count
        guard n >= 2, appNames.contains(words[n - 1]) else { return false }
        return ["open", "launch"].contains(words[n - 2]) || (n >= 3 && words[n - 2] == "to" && ["go", "switch"].contains(words[n - 3]))
    }

    /// Seconds of quiet that end a request: long when the sentence is plainly unfinished, short only for a bare "open <app>".
    /// Punctuation from a partial read is a guess, so it never shortens the wait.
    /// Engine treats anything under 1 as a whole request it may start planning, so keep unfinished at 1 or more.
    public static func pause(after text: String, words spoken: Spoken = .current) -> Double {
        let words = plain(text).split(separator: " ").map(String.init)
        guard let last = words.last else { return 0.8 }
        if spoken.unfinished.contains(last) { return 2.2 }
        let tail = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if tail.hasSuffix(",") || tail.hasSuffix("...") || tail.hasSuffix("\u{2026}") || tail.hasSuffix("-") { return 1.6 }
        // In another language the same rules look at the English twins: "abre o Safari" is whole, "procura" still needs its object.
        let twins = spoken.code == "en" ? words : Clauses.english(words, words: spoken).map(\.key)
        if needsObject.contains(last) || needsObject.contains(twins.last ?? "") || spoken.opens.contains(last) { return 1.6 }
        // In these languages an app name often has "the" before it. In English that makes it a common noun: "open the maps".
        return opensApp(words) || (spoken.code != "en" && opensApp(twins.filter { $0 != "the" })) ? 0.6 : 0.8
    }

    /// The new words go on with a sentence that a pause cut in two: "search for the best" and then "place to see whales".
    /// `gap`: seconds between the last word before and the first word now. Only for a request that has done nothing yet, so reading both halves as one loses nothing.
    public static func goesOn(_ text: String, after before: String, gap: Double, words: Spoken = .current) -> Bool {
        guard gap >= 0, kind(text, words: words) == .request, !corrects(text, words: words), !follows(text, words: words) else { return false }
        // It plainly stopped half way, so the rest may take a while.
        if pause(after: before, words: words) >= 1 { return gap < 3 }
        // A new command is a second request, and both can run at the same time.
        return gap < 2.5 && !Clauses.begins(text)
    }

    /// An open microphone hears other people and videos, so it can refuse a risky step but never approve one.
    public static func refuses(_ text: String, words: Spoken = .current) -> Bool {
        words.refusals.contains(plain(text)) || kind(text, words: words) == .stop
    }

    /// What the owner's words mean while a question is open.
    public enum Answer: Equatable, Sendable {
        case yes, no
        /// Something else for the request that asks, such as "no, the other one". It must not do the step it asked about.
        case instead
        /// For it, or for someone in the room. The AI decides, and the question stays open.
        case maybe
        case nothing
    }

    /// A no always counts. The open microphone never approves: a yes takes a click or the talk key.
    /// `held`: the owner holds the talk key, so all words are certainly theirs and for this question.
    public static func answer(_ text: String, held: Bool = false, after: Bool = true, nameOnly: Bool = false, words: Spoken = .current) -> Answer {
        let named = direct(text), own = named ?? text, called = held || named != nil
        if refuses(text, words: words) || refuses(own, words: words) { return .no }
        if approves(own, words: words) { return held ? .yes : .nothing }
        switch kind(own, words: words) {
        case .stop: return .no
        case .ignore: return held ? .no : .nothing
        case .off: return held ? .no : .maybe
        case .request:
            if called || !nameOnly && after && corrects(own, words: words) { return .instead }
            return nameOnly ? .nothing : .maybe
        }
    }

    /// A spoken yes to a question, from holding the talk key only. The whole answer must be one of Words.approvals.
    public static func approves(_ text: String, words: Spoken = .current) -> Bool { words.approvals.contains(plain(text)) }
}

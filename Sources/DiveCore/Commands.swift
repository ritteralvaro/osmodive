import Foundation

/// The built-in commands in the other languages OsmoDive listens in. A spoken command becomes its English twin
/// ("abre uma nova aba no Safari" is "new tab in Safari"), and Router runs that. So every language gets the same
/// commands with the same checks, at once and with no AI call. Anything not known here goes to the AI, as before.
///
/// The entries are regular expressions, matched without case and accents (Words.fold) against whole words.
/// A wrong entry runs a command nobody asked for, a missing one only costs an AI call. So when in doubt, leave it out.
struct Commands: Sendable {
    typealias Pair = (say: String, means: String)

    /// "Please", "can you": dropped at the start and at the end.
    var polite: String
    /// Whole requests.
    var whole: [Pair]
    /// Tab and window shortcuts, which also work with an app: "nova aba no Safari".
    var tabs: [Pair]
    var down: String, up: String, bottom: String, top: String
    /// How far to scroll. These may stand anywhere: "rola um pouco para baixo".
    var little: String, lot: String, more: String, slowly: String
    /// "The app": dropped before an app's name.
    var app: String
    /// "The", "my".
    var article: String
    /// "A", "a new", "another": then the words are not a name.
    var vague: String
    /// Words that mark a longer task, which belongs to the AI.
    var task: String
    /// "In", "on": before an app or a site.
    var within: String
    var search: String
    /// "For", in "search for".
    var about: String?
    /// Only a word for typing. Where the word also means "write" ("napiš zprávu"), leave it out.
    var type: String?
    var click: String, press: String, choose: String?
    /// "On", after click and press.
    var on: String
    /// "Button", "link", before a control's name.
    var thing: String
    /// Key names.
    var keys: [Pair]

    /// The English words for a spoken command, or nil when it is none.
    static func english(_ raw: String, code: String = SpeechLanguage.current.code) -> String? {
        guard code != "en", let c = all[code] else { return nil }
        return c.english(Said(Router.clean(raw)), Spoken.language(code), stops: stops[code] ?? [])
    }

    private static let stops: [String: Set<String>] = Words.stops.mapValues { Words.set($0) }

    private func english(_ raw: Said, _ spoken: Spoken, stops: Set<String>) -> String? {
        var s = raw
        while s.drop(polite) || s.dropEnd(polite) {}
        guard !s.low.isEmpty else { return nil }
        if stops.contains(OpenTalk.plain(s.text)) { return "stop" }
        if let hit = whole.first(where: { s.all($0.say) }) { return hit.means }
        if let scroll = scroll(s) { return scroll }
        for tab in tabs {
            if s.all(tab.say) { return tab.means }
            var rest = s
            if rest.drop(tab.say), rest.drop(within), let name = name(rest) { return "\(tab.means) in \(name)" }
        }
        if let keys = combo(s), Router.chord(keys) != nil { return keys }
        let opens = spoken.opens.map(NSRegularExpression.escapedPattern(for:)).joined(separator: "|"), joins = spoken.joins.joined(separator: "|")
        var rest = s
        if rest.drop(opens) {
            if let g = rest.groups("(.+?),? (?:\(joins)) (?:\(search))(?: (?:\(about ?? "for")))? (.+)"), let site = site(g[0]), !long(g[1], opens, joins) { return "search \(site) for \(g[1].text)" }
            return name(rest).map { "open \($0)" }
        }
        if rest.drop(search) { return find(rest, opens, joins) }
        if let type, rest.drop(type) { return rest.low.isEmpty || rest.starts(article) || rest.starts(vague) || rest.has(task) ? nil : "type \(rest.text)" }
        if rest.drop(press) {
            var key = rest
            while key.drop(on) || key.drop(article) {}
            if let keys = combo(key), Keys.parse(Router.unhyphen(keys)) != nil { return "press \(keys)" }
            return label(rest).map { "press \($0)" }
        }
        if rest.drop(click) { return label(rest).map { "click \($0)" } }
        if let choose, rest.drop(choose) { return label(rest).map { "choose \($0)" } }
        return nil
    }

    private func scroll(_ s: Said) -> String? {
        if s.all(bottom) { return "scroll to the bottom" }
        if s.all(top) { return "scroll to the top" }
        var t = s
        let amount = t.cut(slowly) ? " slowly" : t.cut(little) ? " a little" : t.cut(lot) ? " a lot" : t.cut(more) ? " more" : ""
        return t.all(down) ? "scroll down" + amount : t.all(up) ? "scroll up" + amount : nil
    }

    /// An app's name, without "the app" before it. Nil when the words are more than a name.
    private func name(_ s: Said) -> String? {
        var s = s
        if s.starts(vague) { return nil }
        _ = s.drop(article)
        if s.drop(app) { _ = s.drop(article) }
        return s.low.isEmpty || s.starts(vague) || s.has(task) || s.low.contains(",") ? nil : s.text
    }

    /// "The Save button" is Save.
    private func label(_ s: Said) -> String? {
        var s = s
        while s.drop(on) || s.drop(article) {}
        if s.drop(thing) { while s.drop(on) || s.drop(article) {} }
        return s.low.isEmpty ? nil : s.text
    }

    private func site(_ s: Said) -> String? {
        var s = s
        while s.drop(article) {}
        return Sites.name(s.low)
    }

    /// "Jazz on YouTube", "on YouTube for jazz", or only "for jazz", which searches in the app in front.
    private func find(_ s: Said, _ opens: String, _ joins: String) -> String? {
        let a = about.map { "(?:(?:\($0)) )?" } ?? ""
        if let g = s.groups("\(a)(.+) (?:\(within)) (.+)"), let site = site(g[1]), !long(g[0], opens, joins) { return "search \(site) for \(g[0].text)" }
        if let g = s.groups("(?:\(within)) (\\S+) \(a)(.+)"), let site = site(g[0]), !long(g[1], opens, joins) { return "search \(site) for \(g[1].text)" }
        var rest = s
        if let about { _ = rest.drop(about) }
        guard !rest.low.isEmpty, !rest.starts(article), !rest.starts(vague), !rest.starts(within), !long(rest, opens, joins) else { return nil }
        return "search for \(rest.text)"
    }

    /// "Jazz and play the first one" goes on after the search.
    private func long(_ s: Said, _ opens: String, _ joins: String) -> Bool {
        s.low.contains(",") || s.has("(?:\(joins)) (?:\([opens, search, click, press, type, choose].compactMap { $0 }.joined(separator: "|")))")
    }

    /// The words with every key name in English, "comando mais t" as "command t".
    private func combo(_ s: Said) -> String? {
        var low = s.low
        for key in keys { low = low.replacingOccurrences(of: #"(?<![\w])(?:"# + key.say + #")(?![\w])"#, with: key.means, options: .regularExpression) }
        low = low.split(separator: " ").joined(separator: " ")
        return low.isEmpty ? nil : low
    }

    /// Every pattern in the form it is matched in.
    private func folded() -> Commands {
        // Groups in the entries only group. The ones that are read later stay the only numbered ones.
        func f(_ s: String) -> String { Said.fold(s).replacingOccurrences(of: #"\((?!\?)"#, with: "(?:", options: .regularExpression) }
        func f(_ p: [Pair]) -> [Pair] { p.map { (f($0.say), $0.means) } }
        return Commands(polite: f(polite), whole: f(whole), tabs: f(tabs), down: f(down), up: f(up), bottom: f(bottom), top: f(top), little: f(little), lot: f(lot), more: f(more),
                        slowly: f(slowly), app: f(app), article: f(article), vague: f(vague), task: f(task), within: f(within), search: f(search), about: about.map(f), type: type.map(f),
                        click: f(click), press: f(press), choose: choose.map(f), on: f(on), thing: f(thing), keys: f(keys))
    }

    static let all: [String: Commands] = ["pt": pt, "es": es, "fr": fr, "it": it, "de": de, "nl": nl, "pl": pl, "cs": cs, "sk": sk].mapValues { $0.folded() }
}

/// What was said, next to its folded form. Both have the same number of characters, so a match in one is a place in the other
/// and names keep their case and accents.
struct Said {
    private(set) var text: String
    private(set) var low: String

    init(_ raw: String) {
        text = raw.replacingOccurrences(of: "’", with: "'").split(whereSeparator: \.isWhitespace).joined(separator: " ")
        low = Self.fold(text)
    }
    /// Words.fold letter by letter. A letter that would become two, such as ß, stays.
    static func fold(_ s: String) -> String { String(s.map { c in let f = Words.fold(String(c)); return f.count == 1 ? f.first! : c }) }
    private init(_ whole: Said, _ r: Range<String.Index>) {
        let from = whole.low.distance(from: whole.low.startIndex, to: r.lowerBound), n = whole.low.distance(from: r.lowerBound, to: r.upperBound)
        low = String(whole.low[r]); text = String(whole.text.dropFirst(from).prefix(n))
        trim()
    }
    private mutating func trim() {
        while let c = low.first, " ,".contains(c) { low.removeFirst(); text.removeFirst() }
        while let c = low.last, " ,".contains(c) { low.removeLast(); text.removeLast() }
    }
    private func range(_ pattern: String) -> Range<String.Index>? {
        low.range(of: pattern, options: .regularExpression).flatMap { $0.isEmpty ? nil : $0 }
    }

    /// The pattern is everything that was said.
    func all(_ p: String) -> Bool { range("^(?:\(p))$") != nil }
    /// It starts with the pattern, as whole words. A pattern that ends on an apostrophe, such as l', needs no space after it.
    func starts(_ p: String) -> Bool { range("^(?:\(p))(?:(?<=')|(?=[ ,]|$))") != nil }
    func has(_ p: String) -> Bool { range("(?:^|(?<= ))(?:\(p))(?=[ ,]|$)") != nil }

    mutating func drop(_ p: String) -> Bool { cut(range("^(?:\(p))(?:(?<=')|(?=[ ,]|$))")) }
    mutating func dropEnd(_ p: String) -> Bool { cut(range("(?<=[ ,])(?:\(p))$")) }
    /// Takes the words out, wherever they stand.
    mutating func cut(_ p: String) -> Bool { cut(range("(?:^|(?<= ))(?:\(p))(?: |$)")) }

    private mutating func cut(_ r: Range<String.Index>?) -> Bool {
        guard let r else { return false }
        let from = low.distance(from: low.startIndex, to: r.lowerBound), n = low.distance(from: r.lowerBound, to: r.upperBound)
        text = String(text.prefix(from)) + String(text.dropFirst(from + n))
        low.removeSubrange(r)
        trim()
        return true
    }

    /// The groups of a pattern that is everything that was said.
    func groups(_ p: String) -> [Said]? {
        guard let re = try? NSRegularExpression(pattern: "^\(p)$"), let m = re.firstMatch(in: low, range: NSRange(low.startIndex..., in: low)) else { return nil }
        let found = (1..<m.numberOfRanges).compactMap { Range(m.range(at: $0), in: low).map { Said(self, $0) } }
        return found.count == m.numberOfRanges - 1 && found.allSatisfy { !$0.low.isEmpty } ? found : nil
    }
}

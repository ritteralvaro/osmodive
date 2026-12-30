import Foundation

/// What OsmoDive is doing right now, for the line it says while a request takes longer.
public enum Doing: Equatable, Sendable {
    /// Nothing planned yet: it reads the app in front.
    case looking(String)
    case opening(String)
    case web(site: String, words: String)
    case typing
    case clicking(String)
    case scrolling
    /// Reads the text of this app to answer or go on.
    case reading(String)
    /// A round is over: it looks at what this app shows now and plans the next one.
    case checking(String)
    case screen, windows, notifications
    /// A step did not work.
    case retrying
    /// The stronger model thinks about it.
    case harder

    /// The step the AI chose. Nil for steps that are over at once or say nothing new.
    public static func step(_ step: Step, label: String?, app: String) -> Doing? {
        switch step {
        case .open(let name): .opening(name)
        case .web(let site, let words): .web(site: site, words: words)
        case .type: .typing
        case .click: label.map(Doing.clicking)
        case .point(_, _, let name): .clicking(name)
        case .scroll, .glide: .scrolling
        case .read: .reading(app)
        case .see: .screen
        case .windows: .windows
        case .notifications: .notifications
        case .hard: .harder
        case .key, .back, .take, .look, .window, .note, .now, .say, .done: nil
        }
    }

    var app: String? {
        switch self {
        case .looking(let a), .opening(let a), .reading(let a), .checking(let a): a
        default: nil
        }
    }
}

/// When OsmoDive speaks while it works, and which words. A quick request stays silent. A slow one hears what is being done,
/// in the AI's own words when it gave some, else from the step that runs. The lines cost no extra turn and no step waits for them.
/// They tell what goes on, never that something is done, and the same line is never said twice in one request.
public struct ProgressTalk: Sendable {
    /// Seconds after the end of talk. A request that acts before that needs no first line.
    public static let first = 1.5
    /// With only the app in front to name, it waits a little longer, since the first step says more.
    public static let blind = 2.5
    /// Nothing new to say for this long: it says that it is still at it.
    public static let quiet = 20.0
    /// Seconds between two lines. A long job is told less and less often.
    static func gap(_ lines: Int) -> Double { min(60, 6 * pow(1.5, Double(max(0, lines - 1)))) }

    private var said: Set<String> = [], last = 0.0, lines = 0
    public init() {}

    /// The line to say now, or nil. `sure`: the words were for OsmoDive and not talk in the room.
    /// `own`: the AI's own line for what comes next, if it is still fresh.
    public mutating func line(at seconds: Double, acted: Bool, sure: Bool, own: String?, doing: Doing?, request: String, language: String) -> String? {
        guard sure else { return nil }
        if lines == 0 {
            // It acted in time, so the first line is not needed.
            if acted { lines = 1; last = seconds; return nil }
            guard seconds >= Self.first else { return nil }
        } else if seconds - last < Self.gap(lines) { return nil }
        let step: String? = if lines == 0, case .looking? = doing, seconds < Self.blind { nil } else { doing.flatMap { Self.text($0, language) } }
        var words = [own.flatMap(Self.spoken), step].compactMap { $0 }.first { !said.contains(OpenTalk.key($0)) }
        if words == nil, lines == 0 ? doing == nil || seconds >= Self.blind : seconds - last >= Self.quiet { words = Self.still(lines == 0, doing?.app, request, language) }
        guard let words else { return nil }
        said.insert(OpenTalk.key(words)); last = seconds; lines += 1
        return words
    }

    /// The AI's line in one short sentence. Filler is not a line: the step says more.
    static func spoken(_ raw: String) -> String? {
        let one = raw.components(separatedBy: .newlines).joined(separator: " ").trimmingCharacters(in: .whitespaces)
        guard (2...14).contains(one.split(separator: " ").count), one.count <= 110 else { return nil }
        return one.last.map { ".!?…".contains($0) } == true ? one : one + "."
    }

    // MARK: words

    private enum Line { case look, open, find, type, click, scroll, read, check, screen, windows, notices, retry, harder, still }

    /// {a} is the app, the page, the control or the words searched for, {b} the site.
    private static let table: [String: [Line: String]] = [
        "en": [.look: "Let me look in {a}.", .open: "Opening {a}.", .find: "Searching {b} for {a}.", .type: "Typing that in.", .click: "Going to {a}.", .scroll: "Looking further down.",
               .read: "Reading what {a} shows.", .check: "Checking {a}.", .screen: "Taking a look at the screen.", .windows: "Going through the open windows.", .notices: "Checking the notifications.",
               .retry: "That didn't work, so I'm trying another way.", .harder: "This one needs a closer look.", .still: "Still on it, in {a}."],
        "pt": [.look: "Vou ver no {a}.", .open: "Vou abrir o {a}.", .find: "Vou procurar {a} no {b}.", .type: "Vou escrever o texto.", .click: "Vou clicar em {a}.", .scroll: "Vou descer mais um pouco.",
               .read: "Vou ler o que tem no {a}.", .check: "Vou conferir no {a}.", .screen: "Vou dar uma olhada na tela.", .windows: "Vou ver as janelas abertas.", .notices: "Vou ver as notificações.",
               .retry: "Assim não deu, vou tentar de outro jeito.", .harder: "Vou pensar melhor nessa.", .still: "Ainda estou nisso, no {a}."],
        "es": [.look: "Voy a mirar en {a}.", .open: "Voy a abrir {a}.", .find: "Voy a buscar {a} en {b}.", .type: "Voy a escribirlo.", .click: "Voy a hacer clic en {a}.", .scroll: "Voy a mirar más abajo.",
               .read: "Voy a leer lo que hay en {a}.", .check: "Voy a comprobarlo en {a}.", .screen: "Voy a mirar la pantalla.", .windows: "Voy a ver las ventanas abiertas.", .notices: "Voy a ver las notificaciones.",
               .retry: "Así no ha funcionado, pruebo de otra forma.", .harder: "Voy a pensarlo mejor.", .still: "Sigo en ello, en {a}."],
        "fr": [.look: "Je regarde dans {a}.", .open: "J'ouvre {a}.", .find: "Je cherche {a} sur {b}.", .type: "J'écris le texte.", .click: "Je clique sur {a}.", .scroll: "Je regarde plus bas.",
               .read: "Je lis ce qu'il y a dans {a}.", .check: "Je vérifie dans {a}.", .screen: "Je regarde l'écran.", .windows: "Je regarde les fenêtres ouvertes.", .notices: "Je regarde les notifications.",
               .retry: "Ça n'a pas marché, j'essaie autrement.", .harder: "J'y réfléchis un peu plus.", .still: "J'y suis encore, dans {a}."],
        "it": [.look: "Guardo in {a}.", .open: "Apro {a}.", .find: "Cerco {a} su {b}.", .type: "Scrivo il testo.", .click: "Faccio clic su {a}.", .scroll: "Guardo più in basso.",
               .read: "Leggo cosa c'è in {a}.", .check: "Controllo in {a}.", .screen: "Guardo lo schermo.", .windows: "Guardo le finestre aperte.", .notices: "Guardo le notifiche.",
               .retry: "Così non ha funzionato, provo in un altro modo.", .harder: "Ci penso un po' meglio.", .still: "Ci sto ancora lavorando, in {a}."],
        "de": [.look: "Ich schaue in {a} nach.", .open: "Ich öffne {a}.", .find: "Ich suche auf {b} nach {a}.", .type: "Ich schreibe den Text.", .click: "Ich klicke auf {a}.", .scroll: "Ich schaue weiter unten.",
               .read: "Ich lese, was in {a} steht.", .check: "Ich prüfe das in {a}.", .screen: "Ich schaue auf den Bildschirm.", .windows: "Ich gehe die offenen Fenster durch.", .notices: "Ich gehe die Mitteilungen durch.",
               .retry: "So ging es nicht, ich versuche es anders.", .harder: "Ich denke genauer darüber nach.", .still: "Ich bin noch dran, in {a}."],
        "nl": [.look: "Ik kijk even in {a}.", .open: "Ik open {a}.", .find: "Ik zoek op {b} naar {a}.", .type: "Ik typ de tekst.", .click: "Ik klik op {a}.", .scroll: "Ik kijk verder naar beneden.",
               .read: "Ik lees wat er in {a} staat.", .check: "Ik controleer het in {a}.", .screen: "Ik kijk naar het scherm.", .windows: "Ik bekijk de open vensters.", .notices: "Ik bekijk de meldingen.",
               .retry: "Dat lukte niet, ik probeer het anders.", .harder: "Ik denk er beter over na.", .still: "Ik ben er nog mee bezig, in {a}."],
        // App names do not bend, so these say "the app" before them.
        "cs": [.look: "Podívám se do aplikace {a}.", .open: "Otevírám {a}.", .find: "Hledám na {b}: {a}.", .type: "Píšu text.", .click: "Klikám na {a}.", .scroll: "Dívám se níž.",
               .read: "Čtu, co je v aplikaci {a}.", .check: "Kontroluji to v aplikaci {a}.", .screen: "Dívám se na obrazovku.", .windows: "Procházím otevřená okna.", .notices: "Procházím oznámení.",
               .retry: "Takhle to nešlo, zkusím to jinak.", .harder: "Ještě to promyslím.", .still: "Pořád na tom pracuji, v aplikaci {a}."],
        "sk": [.look: "Pozriem sa do aplikácie {a}.", .open: "Otváram {a}.", .find: "Hľadám na {b}: {a}.", .type: "Píšem text.", .click: "Klikám na {a}.", .scroll: "Pozerám sa nižšie.",
               .read: "Čítam, čo je v aplikácii {a}.", .check: "Kontrolujem to v aplikácii {a}.", .screen: "Pozerám sa na obrazovku.", .windows: "Prechádzam otvorené okná.", .notices: "Prechádzam oznámenia.",
               .retry: "Takto to nešlo, skúsim to inak.", .harder: "Ešte to premyslím.", .still: "Stále na tom pracujem, v aplikácii {a}."],
        "pl": [.look: "Zajrzę do aplikacji {a}.", .open: "Otwieram {a}.", .find: "Szukam w {b}: {a}.", .type: "Wpisuję tekst.", .click: "Klikam {a}.", .scroll: "Patrzę niżej.",
               .read: "Czytam, co jest w aplikacji {a}.", .check: "Sprawdzam to w aplikacji {a}.", .screen: "Patrzę na ekran.", .windows: "Przeglądam otwarte okna.", .notices: "Przeglądam powiadomienia.",
               .retry: "To nie zadziałało, spróbuję inaczej.", .harder: "Jeszcze to przemyślę.", .still: "Nadal nad tym pracuję, w aplikacji {a}."],
    ]

    /// Names that are not simply written with a capital.
    private static let sites = ["youtube": "YouTube", "github": "GitHub", "linkedin": "LinkedIn", "tiktok": "TikTok", "maps": "Google Maps"]

    static func text(_ doing: Doing, _ language: String) -> String? {
        let lines = table[VoiceRanking.code(language)] ?? table["en"]!
        /// Names and words come from the screen or the AI. Long ones are no use in a spoken line.
        func short(_ s: String) -> String? {
            let one = s.components(separatedBy: .newlines).joined(separator: " ").trimmingCharacters(in: .whitespaces)
            return (1...5).contains(one.split(separator: " ").count) && one.count <= 40 && one.contains(where: \.isLetter) ? one : nil
        }
        func fill(_ l: Line, _ a: String, _ b: String = "") -> String? {
            // The name comes last, so braces inside it stay as they are.
            short(a).flatMap { a in lines[l].map { $0.replacingOccurrences(of: "{b}", with: b).replacingOccurrences(of: "{a}", with: a) } }
        }
        switch doing {
        case .looking(let app): return fill(.look, app)
        case .opening(let app): return fill(.open, app)
        case .web(let site, let words):
            let name = sites[site] ?? (site.contains(".") ? site : site.capitalized)
            return words.isEmpty ? fill(.open, name) : fill(.find, words, name) ?? fill(.open, name)
        case .typing: return lines[.type]
        case .clicking(let label): return fill(.click, label)
        case .scrolling: return lines[.scroll]
        case .reading(let app): return fill(.read, app)
        case .checking(let app): return fill(.check, app)
        case .screen: return lines[.screen]
        case .windows: return lines[.windows]
        case .notifications: return lines[.notices]
        case .retrying: return lines[.retry]
        case .harder: return lines[.harder]
        }
    }

    /// Nothing special to tell: that the work goes on, and where.
    static func still(_ first: Bool, _ app: String?, _ request: String, _ language: String) -> String {
        if !first, let app, let line = text(.looking(app), language) != nil ? (table[VoiceRanking.code(language)] ?? table["en"]!)[.still] : nil { return line.replacingOccurrences(of: "{a}", with: app) }
        switch VoiceRanking.code(language) {
        case "cs": return first ? "Pracuji na tom." : "Pořád na tom pracuji."
        case "sk": return first ? "Pracujem na tom." : "Stále na tom pracujem."
        case "de": return first ? "Bin dran." : "Ich bin noch dran."
        case "es": return first ? "Voy." : "Sigo en ello."
        case "fr": return first ? "Je m'en occupe." : "J'y travaille encore."
        case "it": return first ? "Ci penso io." : "Ci sto ancora lavorando."
        case "nl": return first ? "Ik ben ermee bezig." : "Ik ben er nog mee bezig."
        case "pl": return first ? "Już się tym zajmuję." : "Nadal nad tym pracuję."
        case "pt": return first ? "Pode deixar." : "Ainda estou nisso."
        default:
            guard first else { return "Still working on it." }
            let words = Set(request.lowercased().split { !$0.isLetter }.map(String.init))
            return words.isDisjoint(with: ["find", "search", "check", "look", "what", "which", "where", "who", "when", "how"]) ? "On it." : "Let me look."
        }
    }
}

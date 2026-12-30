import Foundation
import Testing
@testable import DiveCore

private func run(_ said: String, _ code: String, after first: String? = nil) -> Local? {
    var r = Router()
    if let first { _ = r.match(first, now: 0, code: code) }
    return r.match(said, now: 1, code: code)
}
private func key(_ keys: String...) -> Local { .steps([.key(keys)]) }

@Test func portugueseRunsEveryBuiltInCommand() {
    let wanted: [(String, Local)] = [
        ("Para.", .stop), ("cancela", .stop),
        ("Abre o app Notas.", .steps([.open("Notas")])), ("abre o Safari", .steps([.open("Safari")])), ("Você pode abrir o Slack, por favor?", .steps([.open("Slack")])), ("abre o Spotify", .steps([.web("spotify", "")])),
        ("abra as Configurações", .steps([.open("Configurações")])), ("abre a pasta Documentos", .steps([.open("Documentos")])), ("abre a Captura de Tela", .steps([.open("Captura de Tela")])),
        ("Abre uma nova aba no Safari", .steps([.open("Safari"), .key(["cmd", "t"])])), ("nova janela no Chrome", .steps([.open("Chrome"), .key(["cmd", "n"])])),
        ("fecha a aba no Safari", .steps([.open("Safari"), .key(["cmd", "w"])])),
        ("nova aba", key("cmd", "t")), ("abre outra aba nova", key("cmd", "t")), ("Fecha essa guia", key("cmd", "w")), ("reabre a última aba", key("cmd", "shift", "t")),
        ("próxima aba", key("ctrl", "tab")), ("vai para a próxima aba", key("ctrl", "tab")), ("volta para a aba anterior", key("ctrl", "shift", "tab")),
        ("copia", key("cmd", "c")), ("Cola aqui", key("cmd", "v")), ("desfaz", key("cmd", "z")), ("refaz isso", key("cmd", "shift", "z")), ("seleciona tudo", key("cmd", "a")),
        ("aumenta o zoom", key("cmd", "=")), ("diminui o zoom", key("cmd", "-")), ("página para baixo", key("pagedown")),
        ("comando W", key("cmd", "w")), ("comando shift T", key("cmd", "shift", "t")), ("aperta esc", key("escape")), ("aperta a tecla espaço", key("space")), ("aperta comando mais S", key("cmd", "s")),
        ("aperta seta para baixo", key("down")), ("aperta enter", key("return")),
        ("desce", .steps([.scroll(12)])), ("rola um pouco para baixo", .steps([.scroll(4)])), ("desce mais um pouco", .steps([.scroll(4)])), ("sobe bastante", .steps([.scroll(-40)])),
        ("rola pra cima", .steps([.scroll(-12)])), ("desce devagar", .steps([.glide(down: true, toEnd: false)])), ("vai até o final da página", .steps([.glide(down: true, toEnd: true)])),
        ("volta pro topo", .steps([.glide(down: false, toEnd: true)])), ("mostra minhas notificações", .steps([.notifications])),
        ("pesquisa jazz no YouTube", .steps([.web("youtube", "jazz")])), ("procura por Marisa Monte no Spotify", .steps([.web("spotify", "Marisa Monte")])),
        ("busca no Google por previsão do tempo", .steps([.web("google", "previsão do tempo")])), ("abre o YouTube e pesquisa bossa nova", .steps([.web("youtube", "bossa nova")])),
        ("abre a Wikipédia", .steps([.open("Wikipédia")])), ("digita Olá Mundo", .steps([.type(nil, "Olá Mundo")])),
        ("clica", .clickPointer(count: 1, right: false)), ("clica aqui", .clickPointer(count: 1, right: false)), ("clique duplo", .clickPointer(count: 2, right: false)), ("clica com o botão direito", .clickPointer(count: 1, right: true)),
        ("clica em Salvar", .clickLabel("Salvar")), ("clica no botão Enviar", .clickLabel("Enviar")), ("escolhe Ajustes", .clickLabel("Ajustes")),
    ]
    for (said, local) in wanted { #expect(run(said, "pt") == local, "\(said): \(String(describing: run(said, "pt")))") }
    #expect(run("de novo", "pt", after: "desce") == .steps([.scroll(12)]))
    #expect(run("mais um pouco", "pt", after: "desce") == .steps([.scroll(6)]))
    #expect(run("de novo", "pt") == nil)
}

@Test func longerPortugueseTasksGoToTheAI() {
    let tasks = [
        "abre o Safari e toca o primeiro vídeo", "abre uma nova nota", "abre um documento novo", "abre o e-mail do João e responde", "escreve uma mensagem para a Ana", "digita uma mensagem para a Ana",
        "digita o endereço da empresa", "pesquisa jazz no YouTube e toca o primeiro", "procura a música nova no Spotify e toca", "qual é a previsão do tempo?", "toca jazz", "toca no Spotify",
        "copia o texto e cola no Notas", "baixa o volume", "sobe o volume", "desce o volume", "vai para o início", "fecha a janela", "abre isso", "opção 1", "para o João", "mais tarde", "cola de sapato",
    ]
    for said in tasks { #expect(run(said, "pt") == nil, "\(said): \(String(describing: run(said, "pt")))") }
}

@Test func everyLanguageRunsTheMainCommands() {
    // Open an app, new tab in an app, close tab, next tab, copy, undo, scroll down a little, to the top, search, click a control, press a key.
    let said: [String: [String]] = [
        "pt": ["abre o app Safari", "nova aba no Safari", "fecha a aba", "próxima aba", "copia isso", "desfaz", "desce um pouco", "vai para o topo", "pesquisa jazz no YouTube", "clica no botão Salvar", "aperta espaço"],
        "es": ["abre la app Safari", "nueva pestaña en Safari", "cierra la pestaña", "siguiente pestaña", "copia esto", "deshacer", "baja un poco", "ve al principio de la página", "busca jazz en YouTube", "haz clic en el botón Guardar", "pulsa espacio"],
        "fr": ["ouvre l'application Safari", "nouvel onglet dans Safari", "ferme l'onglet", "onglet suivant", "copie ça", "défais", "descends un peu", "remonte tout en haut", "cherche jazz sur YouTube", "clique sur le bouton Enregistrer", "appuie sur espace"],
        "it": ["apri l'app Safari", "nuova scheda in Safari", "chiudi la scheda", "prossima scheda", "copia questo", "annulla l'ultima azione", "scorri un po' in giù", "torna in cima alla pagina", "cerca jazz su YouTube", "clicca sul pulsante Salva", "premi spazio"],
        "de": ["öffne die App Safari", "neuer Tab in Safari", "schließe den Tab", "nächster Tab", "kopieren", "rückgängig machen", "scroll ein bisschen nach unten", "ganz nach oben", "suche nach Jazz auf YouTube", "klicke auf den Knopf Sichern", "drücke die Leertaste"],
        "nl": ["open de app Safari", "nieuw tabblad in Safari", "sluit het tabblad", "volgende tabblad", "kopieer dit", "ongedaan maken", "scroll een beetje omlaag", "ga naar het begin van de pagina", "zoek jazz op YouTube", "klik op de knop Bewaar", "druk op spatie"],
        "pl": ["otwórz aplikację Safari", "nowa karta w Safari", "zamknij kartę", "następna karta", "skopiuj to", "cofnij", "przewiń trochę w dół", "przewiń na samą górę", "wyszukaj jazz na YouTube", "kliknij przycisk Zapisz", "naciśnij spację"],
        "cs": ["otevři aplikaci Safari", "nový panel v Safari", "zavři panel", "další panel", "zkopíruj to", "vrať to zpět", "sjeď trochu dolů", "jdi na začátek stránky", "vyhledej jazz na YouTube", "klikni na tlačítko Uložit", "zmáčkni mezerník"],
        "sk": ["otvor aplikáciu Safari", "nová karta v Safari", "zatvor kartu", "ďalšia karta", "skopíruj to", "vráť to späť", "posuň trochu nadol", "choď na začiatok stránky", "vyhľadaj jazz na YouTube", "klikni na tlačidlo Uložiť", "stlač medzerník"],
    ]
    let names = ["pt": "Salvar", "es": "Guardar", "fr": "Enregistrer", "it": "Salva", "de": "Sichern", "nl": "Bewaar", "pl": "Zapisz", "cs": "Uložit", "sk": "Uložiť"]
    #expect(Set(said.keys) == SpeechLanguage.codes.subtracting(["en"]) && Set(Commands.all.keys) == Set(said.keys))
    for (code, lines) in said {
        let wanted: [Local] = [
            .steps([.open("Safari")]), .steps([.open("Safari"), .key(["cmd", "t"])]), key("cmd", "w"), key("ctrl", "tab"), key("cmd", "c"), key("cmd", "z"), .steps([.scroll(4)]), .steps([.glide(down: false, toEnd: true)]),
            .steps([.web("youtube", code == "de" ? "Jazz" : "jazz")]), .clickLabel(names[code]!), key("space"),
        ]
        #expect(lines.count == wanted.count)
        for (line, local) in zip(lines, wanted) { #expect(run(line, code) == local, "\(code) \(line): \(String(describing: run(line, code)))") }
    }
}

@Test func everyCommandPatternIsValidAndMeansSomething() {
    for (code, c) in Commands.all {
        let one = [c.polite, c.down, c.up, c.bottom, c.top, c.little, c.lot, c.more, c.slowly, c.app, c.article, c.vague, c.task, c.within, c.search, c.about, c.type, c.click, c.press, c.choose, c.on, c.thing].compactMap { $0 }
        for p in one + (c.whole + c.tabs + c.keys).map(\.say) {
            #expect((try? NSRegularExpression(pattern: "^(?:\(p))$")) != nil, "\(code) \(p)")
            #expect("".range(of: "^(?:\(p))$", options: .regularExpression) == nil, "\(code) \(p) matches nothing at all")
        }
        for pair in c.whole + c.tabs {
            var r = Router()
            _ = r.match("scroll down", now: 0, code: "en")
            #expect(r.match(pair.means, now: 1, code: "en") != nil, "\(code) \(pair.means)")
        }
    }
}

@Test func englishKeepsWorkingInEveryLanguageAndNoOtherLanguageCountsInEnglish() {
    for code in SpeechLanguage.codes {
        #expect(run("open Safari", code) == .steps([.open("Safari")]), "\(code)")
        #expect(run("new tab", code) == key("cmd", "t"), "\(code)")
        #expect(run("scroll down a little", code) == .steps([.scroll(4)]), "\(code)")
    }
    for said in ["abre o Safari", "nova aba", "desce", "copia"] { #expect(run(said, "en") == nil, "\(said)") }
}

@Test func aSearchInTheAppInFrontWorksInTheChosenLanguage() {
    #expect(Sites.inApp("procura por Coldplay", bundle: "com.spotify.client", code: "pt") == .web("spotify", "Coldplay"))
    #expect(Sites.inApp("procura a minha playlist", bundle: "com.spotify.client", code: "pt") == nil)
    #expect(Sites.inApp("procura por Coldplay", bundle: "com.apple.Safari", code: "pt") == nil)
    #expect(Sites.inApp("search for Coldplay", bundle: "com.spotify.client", code: "pt") == .web("spotify", "Coldplay"))
}

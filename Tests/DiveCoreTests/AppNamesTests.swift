import Foundation
import Testing
@testable import DiveCore

@Test func appNameInTheOwnersLanguage() throws {
    let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: root) }
    func app(_ name: String) throws -> URL {
        let url = root.appendingPathComponent("\(name).app")
        try FileManager.default.createDirectory(at: url.appendingPathComponent("Contents/Resources/pt.lproj"), withIntermediateDirectories: true)
        return url
    }
    let notes = try app("Notes"), old = try app("Old"), none = try app("None")
    (["pt_BR": ["CFBundleDisplayName": "Notas"], "en": ["CFBundleDisplayName": "Notes"]] as NSDictionary).write(to: notes.appendingPathComponent("Contents/Resources/InfoPlist.loctable"), atomically: true)
    (["CFBundleName": "\u{200E}Ve\u{AD}lho"] as NSDictionary).write(to: old.appendingPathComponent("Contents/Resources/pt.lproj/InfoPlist.strings"), atomically: true)
    #expect(AppNames.local(notes, language: "pt-BR") == "Notas")
    #expect(AppNames.local(notes, language: "en-US") == "Notes")
    #expect(AppNames.local(notes, language: "de-DE") == nil)
    #expect(AppNames.local(old, language: "pt-BR") == "Velho")
    #expect(AppNames.local(none, language: "pt-BR") == nil)
}

@Test func theLocalNameCountsAsNaming() {
    func open(_ app: String, _ id: String, _ local: String?, _ said: String) -> Bool {
        Safety.checkOpen(app: app, bundle: id, alias: app, local: local, request: said) == .allow
    }
    #expect(open("Notes", "com.apple.Notes", "Notas", "Abre o app Notas."))
    #expect(open("Calendar", "com.apple.iCal", "Calendário", "abre o calendário"))
    #expect(!open("Notes", "com.apple.Notes", nil, "Abre o app Notas."))
    #expect(!open("Notes", "com.apple.Notes", "Notas", "lê meu e-mail"))
    // Apps that ask first in English still ask first.
    #expect(!open("System Settings", "com.apple.systempreferences", "Ajustes", "abre os ajustes"))
    #expect(!open("Terminal", "com.apple.Terminal", "Terminal", "abre o terminal"))
}

@Test func homeFoldersHaveTheirFinderName() {
    #expect(AppNames.folder("Documents", language: "pt-BR") == "Documentos")
    #expect(AppNames.folder("Documents", language: "de-DE") == "Dokumente")
    #expect(AppNames.folder("NoSuchFolder", language: "pt-BR") == nil)
}

import Foundation

/// The name an app shows in the owner's language. Notes.app is "Notes" on disk in every language, and FileManager.displayName
/// follows OsmoDive's own languages, which is English only. So "abre o app Notas" did not count as naming the app.
public enum AppNames {
    /// Read from the app's own files. Nil when the app has no name in that language.
    public static func local(_ app: URL, language id: String) -> String? {
        let resources = app.appendingPathComponent("Contents/Resources")
        let table = NSDictionary(contentsOf: resources.appendingPathComponent("InfoPlist.loctable"))
        for tag in tags(id) {
            let found = table?[tag] as? [String: Any] ?? NSDictionary(contentsOf: resources.appendingPathComponent("\(tag).lproj/InfoPlist.strings")) as? [String: Any]
            guard let raw = (found?["CFBundleDisplayName"] ?? found?["CFBundleName"]) as? String else { continue }
            // Some names carry invisible marks, such as a text-direction mark or a soft hyphen.
            let name = String(String.UnicodeScalarView(raw.unicodeScalars.filter { $0.properties.generalCategory != .format })).trimmingCharacters(in: .whitespaces)
            if !name.isEmpty { return name }
        }
        return nil
    }

    /// The name Finder shows for a home folder, such as "Documentos" for Documents. The folder on disk has the English name.
    public static func folder(_ name: String, language id: String) -> String? {
        let all = URL(fileURLWithPath: "/System/Library/CoreServices/SystemFolderLocalizations")
        for tag in tags(id) {
            if let own = NSDictionary(contentsOf: all.appendingPathComponent("\(tag).lproj/SystemFolderLocalizations.strings"))?[name] as? String, !own.isEmpty { return own }
        }
        return nil
    }

    /// pt-BR may be pt_BR, pt-BR or only pt.
    private static func tags(_ id: String) -> [String] { [id.replacingOccurrences(of: "-", with: "_"), id, String(id.prefix { $0 != "-" })] }
}

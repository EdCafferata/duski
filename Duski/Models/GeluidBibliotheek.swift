import Foundation

/// Eén geluid of kant-en-klare mix uit geluiden.json (#8). `isPremium` bepaalt of
/// het abonnement nodig is; gratis is het eerste geluid van elke rij
/// (plus altijd de "Voor jou"-mix).
struct GeluidOptie: Identifiable, Hashable {
    let id: String
    let titel: String
    let emoji: String
    let isPremium: Bool
    let lagen: [LaagSpec]
    let norm: Double
    /// Alle namen in alle talen, in kleine letters: zoeken werkt ook op "rain" of "Regen".
    let zoekTekst: String
}

/// Een rij op het hoofdscherm (Ruis, Regen, Water, …).
struct GeluidRij: Identifiable {
    let id: String
    let titel: String
    let emoji: String
    let opties: [GeluidOptie]
}

/// Alle geluiden van Duski, geladen uit geluiden.json (gemaakt door
/// tools/geluiden/maak_geluiden.py; Android leest hetzelfde bestand).
enum GeluidBibliotheek {
    static let rijen: [GeluidRij] = laad()
    static let alleOpties: [GeluidOptie] = rijen.flatMap(\.opties)
    /// Aantal kant-en-klare mixen (de rij "Mixen").
    static let aantalMixen = rijen.first { $0.id == "mixen" }?.opties.count ?? 0
    private static let index: [String: GeluidOptie] = Dictionary(alleOpties.map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a })

    static func optie(id: String) -> GeluidOptie? { index[id] }

    /// Zoekt in de namen (alle talen); de beste treffers (naam begint met de zoekterm) eerst.
    static func zoek(_ tekst: String) -> [GeluidOptie] {
        let t = tekst.trimmingCharacters(in: .whitespaces).lowercased()
        guard !t.isEmpty else { return [] }
        let treffers = alleOpties.filter { $0.zoekTekst.contains(t) }
        return treffers.filter { $0.titel.lowercased().hasPrefix(t) } + treffers.filter { !$0.titel.lowercased().hasPrefix(t) }
    }

    /// De taal van de app (een van de 8 talen in geluiden.json), anders Engels.
    static var taal: String {
        let voorkeur = Bundle.main.preferredLocalizations.first ?? "en"
        let code = String(voorkeur.prefix(2))
        return ["nl", "en", "de", "fr", "es", "it", "ja", "pt"].contains(code) ? code : "en"
    }

    private struct Bestand: Decodable {
        struct Geluid: Decodable {
            let id: String
            let emoji: String
            let titel: [String: String]
            let premium: Bool
            let lagen: [LaagSpec]
            let norm: Double?
        }
        struct Rij: Decodable {
            let id: String
            let emoji: String
            let titel: [String: String]
            let geluiden: [Geluid]
        }
        let rijen: [Rij]
    }

    private static func laad() -> [GeluidRij] {
        guard let url = Bundle.main.url(forResource: "geluiden", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let bestand = try? JSONDecoder().decode(Bestand.self, from: data) else {
            assertionFailure("geluiden.json ontbreekt of is ongeldig")
            return []
        }
        let taal = taal
        func naam(_ titels: [String: String]) -> String { titels[taal] ?? titels["en"] ?? titels.values.first ?? "" }
        return bestand.rijen.map { rij in
            GeluidRij(id: rij.id, titel: naam(rij.titel), emoji: rij.emoji, opties: rij.geluiden.map { g in
                GeluidOptie(id: g.id, titel: naam(g.titel), emoji: g.emoji, isPremium: g.premium, lagen: g.lagen,
                            norm: g.norm ?? 1, zoekTekst: g.titel.values.joined(separator: " ").lowercased())
            })
        }
    }
}

/// Favoriete geluiden (lang indrukken op een tegel), bewaard op het toestel.
enum Favorieten {
    private static let sleutel = "favorieteGeluiden"
    static func laad() -> [String] { UserDefaults.standard.stringArray(forKey: sleutel) ?? [] }
    static func bewaar(_ ids: [String]) { UserDefaults.standard.set(ids, forKey: sleutel) }
}

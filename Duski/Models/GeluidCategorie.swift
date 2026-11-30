import Foundation

/// Groepen voor de screensaver-kiezer (zie GeluidCategorie+Screensaver.swift).
/// De geluiden zelf staan sinds #8 in geluiden.json (zie GeluidBibliotheek).
enum GeluidCategorie: String, CaseIterable, Codable, Identifiable {
    case kleurruis
    case natuur
    case lichaam
    case overige

    var id: String { rawValue }

    var titel: String {
        switch self {
        case .kleurruis: return String(localized: "Ruis")
        case .natuur: return String(localized: "Natuur")
        case .lichaam: return String(localized: "Lichaam & baby")
        case .overige: return String(localized: "Overige")
        }
    }
}

enum RuisKleur: String, Codable {
    case wit, roze, bruin, grijs, blauw
}

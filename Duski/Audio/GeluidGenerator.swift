import Foundation

/// Elke geluidslaag genereert zijn eigen audio sample-voor-sample — 100% zelf
/// geprogrammeerd, geen opnames of samples van derden nodig (geen rechtenrisico).
protocol GeluidGenerator: AnyObject {
    func volgendeSample(sampleRate: Double) -> Float
}

/// Bouwt de generator voor een geluid uit geluiden.json.
enum GeluidGeneratorFabriek {
    static func maak(voor optie: GeluidOptie) -> GeluidGenerator {
        ReceptGenerator(lagen: optie.lagen, norm: optie.norm, zaad: zaad(optie.id))
    }

    /// Vast "toeval" per geluid (FNV-1a over de id), zodat elk geluid zijn eigen karakter houdt.
    static func zaad(_ id: String) -> UInt32 {
        var h: UInt32 = 2166136261
        for b in id.utf8 { h = (h ^ UInt32(b)) &* 16777619 }
        return h
    }
}

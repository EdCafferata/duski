import Foundation

/// De 29 geluiden van vóór #8 houden hun eigen, met de hand gemaakte generator.
/// In geluiden.json staan ze als laag {"e": "bestaand", "s": {"id": …}}.
enum BestaandeGeluiden {
    static func maak(_ id: String) -> GeluidGenerator? {
        switch id {
        case "wit": return RuisGenerator(kleur: .wit)
        case "roze": return RuisGenerator(kleur: .roze)
        case "bruin": return RuisGenerator(kleur: .bruin)
        case "grijs": return RuisGenerator(kleur: .grijs)
        case "blauw": return RuisGenerator(kleur: .blauw)
        case "regen": return RegenGenerator()
        case "golven": return GolvenGenerator()
        case "wind": return WindGenerator()
        case "vuur": return VuurGenerator()
        case "beek": return BeekGenerator()
        case "onweer": return OnweerGenerator()
        case "hartslag": return HartslagGenerator()
        case "baarmoeder": return BaarmoederGenerator()
        case "ademhaling": return AdemhalingGenerator()
        case "sussen": return SussenGenerator()
        case "fohn": return FohnGenerator()
        case "stofzuiger": return StofzuigerGenerator()
        case "klankschaal": return KlankschaalGenerator()
        case "ventilator": return VentilatorGenerator()
        case "trein": return TreinGenerator()
        case "klok": return KlokGenerator()
        case "vliegtuigcabine": return VliegtuigcabineGenerator()
        case "autorijden": return AutorijdenGenerator()
        case "speeldoos": return SpeeldoosGenerator()
        case "bachprelude": return BachPreludeGenerator()
        case "bachair": return BachAirGenerator()
        case "canon": return CanonGenerator()
        case "gymnopedie": return GymnopedieGenerator()
        case "clairdelune": return ClairDeLuneGenerator()
        default: return nil
        }
    }
}

/// Speelt alle lagen van een recept tegelijk af en brengt ze op een gelijk
/// luidheidsniveau (`norm`, offline gemeten door tools/geluiden/meet.py).
final class ReceptGenerator: GeluidGenerator {
    private let lagen: [GeluidGenerator]
    private let norm: Float
    /// De oude geluiden blijven onaangetast (geen begrenzer).
    private let begrens: Bool

    init(lagen specs: [LaagSpec], norm: Double, zaad: UInt32) {
        var gemaakt: [GeluidGenerator] = []
        for (i, spec) in specs.enumerated() {
            if spec.e == "bestaand" {
                if let g = BestaandeGeluiden.maak(spec.t("id", "")) { gemaakt.append(GeschaaldeLaag(g, Float(spec.g))) }
            } else {
                gemaakt.append(SynthFabriek.maak(spec, zaad: zaad &+ UInt32(i) &* 7919))
            }
        }
        lagen = gemaakt
        self.norm = Float(norm)
        begrens = !(specs.count == 1 && specs[0].e == "bestaand")
    }

    func volgendeSample(sampleRate: Double) -> Float {
        var som: Float = 0
        for laag in lagen { som += laag.volgendeSample(sampleRate: sampleRate) }
        let x = som * norm
        guard begrens else { return x }
        // Zachte begrenzer boven 0,7: voorkomt kraken als lagen toevallig samen pieken (max. 1).
        let a = abs(x)
        guard a > 0.7 else { return x }
        let y = 0.7 + 0.3 * tanh((a - 0.7) / 0.3)
        return x < 0 ? -y : y
    }
}

/// Een bestaande generator met een extra versterking.
final class GeschaaldeLaag: GeluidGenerator {
    private let bron: GeluidGenerator
    private let g: Float
    init(_ bron: GeluidGenerator, _ g: Float) { self.bron = bron; self.g = g }
    func volgendeSample(sampleRate: Double) -> Float { bron.volgendeSample(sampleRate: sampleRate) * g }
}

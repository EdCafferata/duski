import Foundation

// Duski-synthesemotor (#8): een handvol parametrische bouwstenen waarmee de
// geluiden uit geluiden.json worden gemaakt. Alles wordt live berekend, er
// zitten geen opnames in de app. Dezelfde motor bestaat in Kotlin
// (duski-android: audio/Synth.kt); houd beide gelijk.

/// Eén laag uit een recept: een motor ("e"), getal-parameters ("p"),
/// tekst-parameters ("s") en een versterking ("g").
struct LaagSpec: Codable, Hashable {
    let e: String
    var p: [String: Double] = [:]
    var s: [String: String] = [:]
    var g: Double = 1

    init(e: String, p: [String: Double] = [:], s: [String: String] = [:], g: Double = 1) {
        self.e = e; self.p = p; self.s = s; self.g = g
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        e = try c.decode(String.self, forKey: .e)
        p = try c.decodeIfPresent([String: Double].self, forKey: .p) ?? [:]
        s = try c.decodeIfPresent([String: String].self, forKey: .s) ?? [:]
        g = try c.decodeIfPresent(Double.self, forKey: .g) ?? 1
    }

    func d(_ k: String, _ standaard: Double) -> Double { p[k] ?? standaard }
    func t(_ k: String, _ standaard: String) -> String { s[k] ?? standaard }
}

/// Snelle, zaaibare ruisbron (xorshift32), zodat elk geluid zijn eigen "toeval" heeft.
struct Toeval {
    private var x: UInt32
    init(zaad: UInt32) { x = zaad == 0 ? 0x9E3779B9 : zaad }
    mutating func volgende() -> UInt32 {
        x ^= x << 13; x ^= x >> 17; x ^= x << 5
        return x
    }
    /// Gelijkverdeeld in -1...1.
    mutating func ruis() -> Float { Float(Int32(bitPattern: volgende())) / 2147483648.0 }
    /// Gelijkverdeeld in 0..<1.
    mutating func eenheid() -> Float { Float(volgende() >> 8) / 16777216.0 }
}

@inline(__always) func eenPoolCoef(_ fc: Double, _ sr: Double) -> Float {
    Float(1 - exp(-2 * Double.pi * max(1, fc) / sr))
}

/// Eerste-orde laag- of hoogdoorlaat.
struct EenPool {
    var y: Float = 0
    mutating func laag(_ x: Float, _ a: Float) -> Float { y += a * (x - y); return y }
    mutating func hoog(_ x: Float, _ a: Float) -> Float { y += a * (x - y); return x - y }
}

/// RBJ-bandfilter (constante piekversterking 0 dB).
struct Band {
    var b0: Float = 0, b2: Float = 0, a1: Float = 0, a2: Float = 0
    var x1: Float = 0, x2: Float = 0, y1: Float = 0, y2: Float = 0
    mutating func zet(f: Double, q: Double, sr: Double) {
        let w = 2 * Double.pi * min(f, sr * 0.45) / sr
        let alfa = sin(w) / (2 * max(0.3, q))
        let a0 = 1 + alfa
        b0 = Float(alfa / a0); b2 = -b0
        a1 = Float(-2 * cos(w) / a0); a2 = Float((1 - alfa) / a0)
    }
    mutating func stap(_ x: Float) -> Float {
        let y = b0 * x + b2 * x2 - a1 * y1 - a2 * y2
        x2 = x1; x1 = x; y2 = y1; y1 = y
        return y
    }
}

/// Gekleurde ruis (zelfde formules als RuisGenerator).
struct KleurRuis {
    let kleur: String
    var b0: Float = 0, b1: Float = 0, b2: Float = 0, bruin: Float = 0, vorige: Float = 0
    mutating func stap(_ wit: Float) -> Float {
        switch kleur {
        case "roze":
            b0 = 0.99765 * b0 + wit * 0.0990460
            b1 = 0.96300 * b1 + wit * 0.2965164
            b2 = 0.57000 * b2 + wit * 1.0526913
            return (b0 + b1 + b2 + wit * 0.1848) * 0.22
        case "bruin":
            bruin = (bruin + 0.02 * wit) / 1.02
            return bruin * 7
        case "blauw":
            let v = wit - vorige; vorige = wit
            return v * 0.7
        default:
            return wit
        }
    }
}

/// Bouwt de generator voor één laag.
enum SynthFabriek {
    static func maak(_ l: LaagSpec, zaad: UInt32) -> GeluidGenerator {
        switch l.e {
        case "ruis": return RuisLaag(l, zaad)
        case "druppels": return DruppelLaag(l, zaad)
        case "golf": return GolfLaag(l, zaad)
        case "toon": return ToonLaag(l, zaad)
        case "puls": return PulsLaag(l, zaad)
        case "vogel": return VogelLaag(l, zaad)
        case "bel": return BelLaag(l, zaad)
        case "melodie": return MelodieLaag(l, zaad)
        default: return StilteLaag()
        }
    }
}

final class StilteLaag: GeluidGenerator {
    func volgendeSample(sampleRate: Double) -> Float { 0 }
}

/// Gefilterde, gekleurde ruis met een trage ademhaling.
/// p: hp, lp (Hz), lfo (Hz), diepte (0-1), lfo2 (Hz, tweede trage golf). s: k (wit/roze/bruin/blauw).
final class RuisLaag: GeluidGenerator {
    private let l: LaagSpec
    private var rng: Toeval
    private var kleur: KleurRuis
    private var hp1 = EenPool(), hp2 = EenPool(), lp1 = EenPool(), lp2 = EenPool()
    private var aH: Float = 0, aL: Float = 0, sr: Double = 0
    private var fase1: Double = 0, fase2: Double = 0
    init(_ l: LaagSpec, _ zaad: UInt32) {
        self.l = l; rng = Toeval(zaad: zaad); kleur = KleurRuis(kleur: l.t("k", "wit"))
        fase1 = Double(zaad % 1000) / 1000
    }
    func volgendeSample(sampleRate: Double) -> Float {
        if sr != sampleRate {
            sr = sampleRate
            aH = eenPoolCoef(l.d("hp", 20), sr); aL = eenPoolCoef(l.d("lp", sr * 0.45), sr)
        }
        var x = kleur.stap(rng.ruis())
        if l.d("hp", 0) > 0 { x = hp2.hoog(hp1.hoog(x, aH), aH) }
        if l.d("lp", 0) > 0 { x = lp2.laag(lp1.laag(x, aL), aL) }
        let d = l.d("diepte", 0)
        var mod: Double = 1
        if d > 0 {
            fase1 += l.d("lfo", 0.08) / sr; if fase1 >= 1 { fase1 -= 1 }
            fase2 += l.d("lfo2", 0.031) / sr; if fase2 >= 1 { fase2 -= 1 }
            let golf = 0.6 * sin(2 * .pi * fase1) + 0.4 * sin(2 * .pi * fase2)
            mod = 1 - d * 0.5 * (1 - golf)
        }
        return x * Float(mod) * Float(l.g) * 0.5
    }
}

/// Losse tikjes door een resonantiefilter: regen op allerlei oppervlakken,
/// knisperend vuur, druppels, grind, typen.
/// p: dichtheid (/s), decay (s), f (Hz), q, var (0-1 spreiding f), bed (0-1 ruisbed),
///    bedLp (Hz), golf (Hz, trage variatie in dichtheid), golfD (0-1), luid (0-1 spreiding sterkte).
final class DruppelLaag: GeluidGenerator {
    private struct Stem { var band = Band(); var energie: Float = 0; var verval: Float = 0 }
    private let l: LaagSpec
    private var rng: Toeval
    private var stemmen = [Stem](repeating: Stem(), count: 6)
    private var volgendeStem = 0
    private var bedLp = EenPool(), bedLp2 = EenPool()
    private var aBed: Float = 0, sr: Double = 0, fase: Double = 0
    private var eerste = true
    init(_ l: LaagSpec, _ zaad: UInt32) { self.l = l; rng = Toeval(zaad: zaad) }
    func volgendeSample(sampleRate: Double) -> Float {
        if sr != sampleRate { sr = sampleRate; aBed = eenPoolCoef(l.d("bedLp", 3000), sr) }
        fase += l.d("golf", 0.05) / sr; if fase >= 1 { fase -= 1 }
        let dichtheid = l.d("dichtheid", 20) * (1 - l.d("golfD", 0) * 0.5 * (1 - sin(2 * .pi * fase)))
        if eerste || Double(rng.eenheid()) < dichtheid / sr {
            eerste = false
            var s = stemmen[volgendeStem]
            let spreiding = l.d("var", 0.3)
            let f = l.d("f", 2500) * pow(2, Double(rng.ruis()) * spreiding * 1.5)
            s.band.zet(f: f, q: l.d("q", 2), sr: sr)
            let luid = l.d("luid", 0.6)
            s.energie = Float(1 - luid * Double(rng.eenheid()))
            s.verval = Float(exp(-1 / (max(0.0005, l.d("decay", 0.01) * (0.6 + 0.8 * Double(rng.eenheid()))) * sr)))
            stemmen[volgendeStem] = s
            volgendeStem = (volgendeStem + 1) % stemmen.count
        }
        var uit: Float = 0
        for i in stemmen.indices where stemmen[i].energie > 0.0001 {
            uit += stemmen[i].band.stap(rng.ruis() * stemmen[i].energie)
            stemmen[i].energie *= stemmen[i].verval
        }
        let bed = Float(l.d("bed", 0))
        if bed > 0 { uit += bedLp2.laag(bedLp.laag(rng.ruis(), aBed), aBed) * bed * 1.5 }
        return uit * Float(l.g) * 1.4
    }
}

/// Aanzwellende en wegebbende ruis: golven, branding, windvlagen, ademhaling.
/// p: periode (s), var (0-1), hp, lp (Hz), min (0-1 bodem), aanloop (0-1 deel van de periode omhoog),
///    sweep (Hz, filter gaat mee open met de golf). s: k (kleur).
final class GolfLaag: GeluidGenerator {
    private let l: LaagSpec
    private var rng: Toeval
    private var kleur: KleurRuis
    private var hp1 = EenPool(), lp1 = EenPool(), lp2 = EenPool()
    private var sr: Double = 0, aH: Float = 0
    private var fase: Double = 0, periode: Double = 8
    init(_ l: LaagSpec, _ zaad: UInt32) {
        self.l = l; rng = Toeval(zaad: zaad); kleur = KleurRuis(kleur: l.t("k", "roze"))
        periode = l.d("periode", 8); fase = Double(zaad % 997) / 997
    }
    func volgendeSample(sampleRate: Double) -> Float {
        if sr != sampleRate { sr = sampleRate; aH = eenPoolCoef(l.d("hp", 30), sr) }
        fase += 1 / (periode * sr)
        if fase >= 1 {
            fase -= 1
            periode = l.d("periode", 8) * (1 + l.d("var", 0.2) * Double(rng.ruis()))
        }
        let aanloop = l.d("aanloop", 0.4)
        let env: Double = fase < aanloop ? sin(.pi / 2 * fase / aanloop) : cos(.pi / 2 * (fase - aanloop) / (1 - aanloop))
        let vorm = env * env
        let laag = l.d("min", 0.15)
        let amp = laag + (1 - laag) * vorm
        let lp = l.d("lp", 2500) + l.d("sweep", 0) * vorm
        let aL = eenPoolCoef(lp, sr)
        var x = kleur.stap(rng.ruis())
        x = hp1.hoog(x, aH)
        x = lp2.laag(lp1.laag(x, aL), aL)
        return x * Float(amp * l.g) * 0.9
    }
}

/// Een aanhoudende toon met boventonen: brommen, zoemen, drones, klankschalen,
/// motoren, binaurale-achtige zweving (twee bijna gelijke tonen).
/// p: f (Hz), n (aantal boventonen), roll (0-1 afname per boventoon), vib (Hz), vibD (centen),
///    trem (Hz), tremD (0-1), zweef (Hz verschil voor een tweede stem), ruis (0-1 adem/ruisbijmenging),
///    ruisLp (Hz), drift (centen trage drift), even (0-1 gewicht even boventonen).
final class ToonLaag: GeluidGenerator {
    private let l: LaagSpec
    private var rng: Toeval
    private var fasen = [Double](repeating: 0, count: 16)
    private var fase2: Double = 0, vibFase: Double = 0, tremFase: Double = 0, driftFase: Double = 0
    private var ruisLp = EenPool(), ruisLp2 = EenPool()
    private var sr: Double = 0, aR: Float = 0
    private var gewichten: [Double] = []
    init(_ l: LaagSpec, _ zaad: UInt32) {
        self.l = l; rng = Toeval(zaad: zaad)
        let n = max(1, min(16, Int(l.d("n", 4))))
        let roll = l.d("roll", 0.5), even = l.d("even", 1)
        var som = 0.0
        for k in 1...n {
            var w = pow(roll, Double(k - 1))
            if k % 2 == 0 { w *= even }
            gewichten.append(w); som += w
        }
        gewichten = gewichten.map { $0 / max(som, 0.0001) }
        driftFase = Double(zaad % 991) / 991
    }
    func volgendeSample(sampleRate: Double) -> Float {
        if sr != sampleRate { sr = sampleRate; aR = eenPoolCoef(l.d("ruisLp", 1200), sr) }
        vibFase += l.d("vib", 0) / sr; if vibFase >= 1 { vibFase -= 1 }
        tremFase += l.d("trem", 0) / sr; if tremFase >= 1 { tremFase -= 1 }
        driftFase += 0.013 / sr; if driftFase >= 1 { driftFase -= 1 }
        let centen = l.d("vibD", 0) * sin(2 * .pi * vibFase) + l.d("drift", 0) * sin(2 * .pi * driftFase)
        let f = l.d("f", 110) * pow(2, centen / 1200)
        var x = 0.0
        for k in gewichten.indices {
            let fk = f * Double(k + 1)
            if fk > sr * 0.45 { break }
            fasen[k] += fk / sr; if fasen[k] >= 1 { fasen[k] -= 1 }
            x += gewichten[k] * sin(2 * .pi * fasen[k])
        }
        let zweef = l.d("zweef", 0)
        if zweef > 0 {
            fase2 += (f + zweef) / sr; if fase2 >= 1 { fase2 -= 1 }
            x = 0.6 * x + 0.6 * sin(2 * .pi * fase2)
        }
        let tremD = l.d("tremD", 0)
        let trem = 1 - tremD * 0.5 * (1 - sin(2 * .pi * tremFase))
        var uit = Float(x * trem) * 0.5
        let r = Float(l.d("ruis", 0))
        if r > 0 { uit += ruisLp2.laag(ruisLp.laag(rng.ruis(), aR), aR) * r * 1.2 }
        return uit * Float(l.g)
    }
}

/// Ritmische tikken of bonzen: hartslag, klok, trein over de rails, voetstappen,
/// ruitenwissers, metronoom, paardenhoeven.
/// p: bpm, sub (stappen per tel), f (Hz, 0 = ruistik), decay (s), ruis (0-1), lp (Hz voor ruistik),
///    jitter (0-1 timingvariatie), swing (0-1), bed (0-1 ruisbed), bedLp (Hz).
/// s: patroon ("1,0.6,0,0" = sterkte per stap).
final class PulsLaag: GeluidGenerator {
    private let l: LaagSpec
    private var rng: Toeval
    private let patroon: [Float]
    private var stap = 0
    private var teller: Double = 0, volgendeTik: Double = 0
    private var env: Float = 0, verval: Float = 0
    private var toonFase: Double = 0, toonF: Double = 0
    private var tikBand = Band(), bedLp = EenPool(), bedLp2 = EenPool()
    private var sr: Double = 0, aBed: Float = 0
    init(_ l: LaagSpec, _ zaad: UInt32) {
        self.l = l; rng = Toeval(zaad: zaad)
        let p = l.t("patroon", "1").split(separator: ",").compactMap { Float($0.trimmingCharacters(in: .whitespaces)) }
        patroon = p.isEmpty ? [1] : p
    }
    func volgendeSample(sampleRate: Double) -> Float {
        if sr != sampleRate {
            sr = sampleRate
            aBed = eenPoolCoef(l.d("bedLp", 400), sr)
            tikBand.zet(f: l.d("lp", 2000), q: 1.2, sr: sr)
            verval = Float(exp(-1 / (max(0.002, l.d("decay", 0.08)) * sr)))
        }
        teller += 1
        if teller >= volgendeTik {
            let sterkte = patroon[stap % patroon.count]
            if sterkte > 0 {
                env = sterkte * Float(1 - 0.25 * l.d("jitter", 0) * Double(rng.eenheid()))
                toonF = l.d("f", 60) * (1 + 0.02 * Double(rng.ruis()))
                toonFase = 0
            }
            let stapDuur = 60 / (max(1, l.d("bpm", 60)) * max(1, l.d("sub", 1))) * sr
            let swing = (stap % 2 == 0 ? 1 : -1) * l.d("swing", 0) * 0.3
            let jitter = l.d("jitter", 0) * 0.15 * Double(rng.ruis())
            volgendeTik = teller + stapDuur * (1 + swing + jitter)
            stap += 1
        }
        var uit: Float = 0
        if env > 0.0001 {
            if toonF > 0 {
                toonFase += toonF / sr; if toonFase >= 1 { toonFase -= 1 }
                uit += Float(sin(2 * .pi * toonFase)) * env * Float(1 - l.d("ruis", 0))
            }
            let r = toonF > 0 ? Float(l.d("ruis", 0)) : 1
            if r > 0 { uit += tikBand.stap(rng.ruis()) * env * r * 2.5 }
            env *= verval
        }
        let bed = Float(l.d("bed", 0))
        if bed > 0 { uit += bedLp2.laag(bedLp.laag(rng.ruis(), aBed), aBed) * bed * 2 }
        return uit * Float(l.g) * 0.8
    }
}

/// Getjilp en gezang: vogels, krekels, kikkers, cicaden, uilen.
/// p: f (Hz), bereik (Hz glijding binnen een tjilp, mag negatief), duur (s per tjilp),
///    herhaal (tjilpjes per roep), pauze (s tussen tjilpjes), dichtheid (roepen/s), trill (Hz AM),
///    var (0-1 spreiding), harm (0-1 boventoon), ruis (0-1 ademruis).
final class VogelLaag: GeluidGenerator {
    private struct Roep { var actief = false; var t: Double = 0; var f: Double = 0; var tjilp = 0; var aantal = 1; var fase: Double = 0; var amp: Float = 1 }
    private let l: LaagSpec
    private var rng: Toeval
    private var roepen = [Roep](repeating: Roep(), count: 4)
    private var trillFase: Double = 0
    private var ruisBand = Band()
    private var sr: Double = 0
    private var eerste = true
    init(_ l: LaagSpec, _ zaad: UInt32) { self.l = l; rng = Toeval(zaad: zaad) }
    func volgendeSample(sampleRate: Double) -> Float {
        if sr != sampleRate { sr = sampleRate; ruisBand.zet(f: l.d("f", 3000), q: 4, sr: sr) }
        if eerste || Double(rng.eenheid()) < l.d("dichtheid", 0.4) / sr, let vrij = roepen.firstIndex(where: { !$0.actief }) {
            eerste = false
            let spreiding = l.d("var", 0.15)
            roepen[vrij] = Roep(actief: true, t: 0, f: l.d("f", 3000) * pow(2, Double(rng.ruis()) * spreiding),
                                tjilp: 0, aantal: max(1, Int(l.d("herhaal", 3) * (0.7 + 0.6 * Double(rng.eenheid())))),
                                fase: 0, amp: 0.5 + 0.5 * rng.eenheid())
        }
        trillFase += l.d("trill", 0) / sr; if trillFase >= 1 { trillFase -= 1 }
        let duur = max(0.005, l.d("duur", 0.08)), pauze = l.d("pauze", 0.06)
        var uit: Float = 0
        for i in roepen.indices where roepen[i].actief {
            var r = roepen[i]
            r.t += 1 / sr
            let cyclus = duur + pauze
            let binnen = r.t - Double(r.tjilp) * cyclus
            if binnen >= cyclus { r.tjilp += 1; if r.tjilp >= r.aantal { r.actief = false; roepen[i] = r; continue } }
            if binnen < duur {
                let x = binnen / duur
                let env = sin(.pi * x)
                let f = r.f + l.d("bereik", 1000) * (x - 0.5)
                r.fase += f / sr; if r.fase >= 1 { r.fase -= 1 }
                var s = sin(2 * .pi * r.fase) + l.d("harm", 0.2) * sin(4 * .pi * r.fase)
                let trill = l.d("trill", 0) > 0 ? 0.5 + 0.5 * sin(2 * .pi * trillFase) : 1
                s *= env * trill
                uit += Float(s) * r.amp
                if l.d("ruis", 0) > 0 { uit += ruisBand.stap(rng.ruis()) * Float(env * l.d("ruis", 0)) * r.amp }
            }
            roepen[i] = r
        }
        return uit * Float(l.g) * 0.35
    }
}

/// Aangeslagen tonen die uitklinken: windgong, belletjes, kalimba, druppels in een grot,
/// klankschalen. Kiest willekeurig uit de opgegeven noten.
/// p: basis (Hz), dichtheid (aanslagen/s), decay (s), fm (verhouding), fmI (index), helder (0-1),
///    var (centen ontstemming). s: noten ("0,2,4,7,9" halve tonen boven basis).
final class BelLaag: GeluidGenerator {
    private struct Stem { var f: Double = 0; var fase: Double = 0; var modFase: Double = 0; var env: Float = 0; var verval: Float = 0 }
    private let l: LaagSpec
    private var rng: Toeval
    private let noten: [Double]
    private var stemmen = [Stem](repeating: Stem(), count: 8)
    private var volgende = 0
    private var sr: Double = 0
    private var eerste = true
    init(_ l: LaagSpec, _ zaad: UInt32) {
        self.l = l; rng = Toeval(zaad: zaad)
        let n = l.t("noten", "0,2,4,7,9").split(separator: ",").compactMap { Double($0.trimmingCharacters(in: .whitespaces)) }
        noten = n.isEmpty ? [0] : n
    }
    func volgendeSample(sampleRate: Double) -> Float {
        sr = sampleRate
        if eerste || Double(rng.eenheid()) < l.d("dichtheid", 0.5) / sr {
            eerste = false
            let toon = noten[Int(rng.volgende() % UInt32(noten.count))]
            let centen = l.d("var", 5) * Double(rng.ruis())
            var s = Stem()
            s.f = l.d("basis", 523.25) * pow(2, (toon * 100 + centen) / 1200)
            s.env = 0.5 + 0.5 * rng.eenheid()
            s.verval = Float(exp(-1 / (max(0.05, l.d("decay", 2)) * sr)))
            stemmen[volgende] = s
            volgende = (volgende + 1) % stemmen.count
        }
        let fm = l.d("fm", 3.5), fmI = l.d("fmI", 1.2), helder = Float(l.d("helder", 0.5))
        var uit: Float = 0
        for i in stemmen.indices where stemmen[i].env > 0.0005 {
            stemmen[i].modFase += stemmen[i].f * fm / sr; if stemmen[i].modFase >= 1 { stemmen[i].modFase -= 1 }
            let mod = sin(2 * .pi * stemmen[i].modFase) * fmI * Double(stemmen[i].env * helder + (1 - helder) * 0.2)
            stemmen[i].fase += stemmen[i].f / sr; if stemmen[i].fase >= 1 { stemmen[i].fase -= 1 }
            uit += Float(sin(2 * .pi * stemmen[i].fase + mod)) * stemmen[i].env
            stemmen[i].env *= stemmen[i].verval
        }
        return uit * Float(l.g) * 0.3
    }
}

/// Een melodie uit het recept zelf (rechtenvrije composities, eigen arrangement).
/// s: noten ("C4:1 E4:1 G4:2 R:1 …", duur in tellen; R = rust), klank (speeldoos/piano/harp/fluit/celesta/marimba/strijkers).
/// p: bpm, oct (octaven verschuiving), legato (0-1), pauze (tellen stilte na het einde).
final class MelodieLaag: GeluidGenerator {
    private struct Noot { let f: Double; let tellen: Double }
    private let l: LaagSpec
    private var rng: Toeval
    private let noten: [Noot]
    private let klank: String
    private var index = 0
    private var tijdInNoot: Double = 0, nootDuur: Double = 0
    private var fase: Double = 0, fase2: Double = 0, env: Float = 0
    private var sr: Double = 0
    private var huidige = Noot(f: 0, tellen: 1)
    init(_ l: LaagSpec, _ zaad: UInt32) {
        self.l = l; rng = Toeval(zaad: zaad); klank = l.t("klank", "speeldoos")
        let oct = l.d("oct", 0)
        var lijst: [Noot] = []
        for stuk in l.t("noten", "C4:1").split(separator: " ") {
            let delen = stuk.split(separator: ":")
            let tellen = delen.count > 1 ? Double(delen[1]) ?? 1 : 1
            lijst.append(Noot(f: MelodieLaag.frequentie(String(delen[0])) * pow(2, oct), tellen: tellen))
        }
        lijst.append(Noot(f: 0, tellen: l.d("pauze", 2)))
        noten = lijst
    }
    static func frequentie(_ naam: String) -> Double {
        guard naam != "R", let letter = naam.first else { return 0 }
        let basis: [Character: Int] = ["C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11]
        var halve = basis[letter] ?? 0
        var rest = naam.dropFirst()
        if rest.first == "#" { halve += 1; rest = rest.dropFirst() } else if rest.first == "b" { halve -= 1; rest = rest.dropFirst() }
        let octaaf = Int(rest) ?? 4
        let midi = (octaaf + 1) * 12 + halve
        return 440 * pow(2, Double(midi - 69) / 12)
    }
    func volgendeSample(sampleRate: Double) -> Float {
        if sr != sampleRate { sr = sampleRate; nootDuur = 0 }
        if tijdInNoot >= nootDuur {
            huidige = noten[index % noten.count]; index += 1
            nootDuur = huidige.tellen * 60 / max(20, l.d("bpm", 72)) * sr
            tijdInNoot = 0
            if huidige.f > 0 { env = 1; fase = 0; fase2 = 0 }
        }
        tijdInNoot += 1
        guard huidige.f > 0 else { env *= 0.9995; return 0 }
        let f = huidige.f
        fase += f / sr; if fase >= 1 { fase -= 1 }
        fase2 += f * 2.0 / sr; if fase2 >= 1 { fase2 -= 1 }
        let t = tijdInNoot / sr
        let legato = l.d("legato", 0.6)
        var s: Double
        var amp: Double
        switch klank {
        case "fluit":
            s = sin(2 * .pi * fase) + 0.08 * sin(2 * .pi * fase2) + 0.02 * Double(rng.ruis())
            amp = min(1, t / 0.06) * (tijdInNoot < nootDuur * legato ? 1 : max(0, 1 - (tijdInNoot - nootDuur * legato) / (nootDuur * (1 - legato) + 1)))
        case "strijkers":
            s = sin(2 * .pi * fase) + 0.5 * sin(2 * .pi * fase2) + 0.25 * sin(6 * .pi * fase)
            amp = min(1, t / 0.25) * (tijdInNoot < nootDuur * legato ? 1 : max(0, 1 - (tijdInNoot - nootDuur * legato) / (nootDuur * (1 - legato) + 1)))
        case "piano":
            s = sin(2 * .pi * fase) + 0.35 * sin(2 * .pi * fase2) + 0.12 * sin(6 * .pi * fase)
            amp = min(1, t / 0.004) * exp(-t / 0.9)
        case "harp":
            s = sin(2 * .pi * fase) + 0.25 * sin(2 * .pi * fase2)
            amp = min(1, t / 0.003) * exp(-t / 1.4)
        case "marimba":
            s = sin(2 * .pi * fase) + 0.2 * sin(2 * .pi * fase * 4)
            amp = min(1, t / 0.002) * exp(-t / 0.35)
        case "celesta":
            s = sin(2 * .pi * fase + 0.8 * sin(2 * .pi * fase * 3.5) * exp(-t / 0.2))
            amp = min(1, t / 0.002) * exp(-t / 1.1)
        default: // speeldoos
            s = sin(2 * .pi * fase + 1.2 * sin(2 * .pi * fase * 5.4) * exp(-t / 0.08)) + 0.15 * sin(2 * .pi * fase2)
            amp = min(1, t / 0.002) * exp(-t / 0.7)
        }
        return Float(s * amp) * Float(l.g) * 0.32
    }
}

import Foundation
// Rendert geluiden uit geluiden.json naar 16-bit mono WAV, met exact dezelfde
// motor als de app (Synth.swift + Recept.swift + de oude generatoren).
// gebruik: duskirender <geluiden.json> <uitmap> <seconden> [sampleRate] [id …]
struct Geluid: Codable { let id: String; let lagen: [LaagSpec]; var norm: Double? }
struct Rij: Codable { let id: String; let geluiden: [Geluid] }
struct Bibliotheek: Codable { let rijen: [Rij] }

let a = CommandLine.arguments
let bib = try JSONDecoder().decode(Bibliotheek.self, from: Data(contentsOf: URL(fileURLWithPath: a[1])))
let uit = a[2], sec = Double(a[3])!
let sr = a.count > 4 ? Double(a[4])! : 32000
let alleen = Set(a.dropFirst(5))
let n = Int(sec * sr)

func zaad(_ s: String) -> UInt32 { var h: UInt32 = 2166136261; for b in s.utf8 { h = (h ^ UInt32(b)) &* 16777619 }; return h }

func wav(_ samples: [Int16], _ pad: String) {
    var d = Data()
    func u32(_ v: UInt32) { var x = v.littleEndian; d.append(Data(bytes: &x, count: 4)) }
    func u16(_ v: UInt16) { var x = v.littleEndian; d.append(Data(bytes: &x, count: 2)) }
    d.append("RIFF".data(using: .ascii)!); u32(UInt32(36 + samples.count * 2)); d.append("WAVEfmt ".data(using: .ascii)!)
    u32(16); u16(1); u16(1); u32(UInt32(sr)); u32(UInt32(sr) * 2); u16(2); u16(16)
    d.append("data".data(using: .ascii)!); u32(UInt32(samples.count * 2))
    samples.withUnsafeBufferPointer { d.append(Data(buffer: $0)) }
    try! d.write(to: URL(fileURLWithPath: pad))
}

let groep = DispatchGroup()
let wachtrij = DispatchQueue(label: "render", attributes: .concurrent)
let sem = DispatchSemaphore(value: ProcessInfo.processInfo.activeProcessorCount)
for rij in bib.rijen { for g in rij.geluiden where alleen.isEmpty || alleen.contains(g.id) {
    sem.wait(); groep.enter()
    wachtrij.async {
        let gen = ReceptGenerator(lagen: g.lagen, norm: g.norm ?? 1, zaad: zaad(g.id))
        var buf = [Int16](repeating: 0, count: n)
        for i in 0..<n {
            let x = max(-1, min(1, gen.volgendeSample(sampleRate: sr)))
            buf[i] = Int16(x * 32767)
        }
        wav(buf, "\(uit)/\(g.id).wav")
        sem.signal(); groep.leave()
    }
} }
groep.wait()

import AVFoundation
import Combine

/// Beheert de audio-graaf: elke actieve geluidslaag krijgt een eigen
/// AVAudioSourceNode die zijn generator sample-voor-sample uitvraagt, gemixt via
/// AVAudioEngine's mainMixerNode. Alles 100% on-device gegenereerd.
final class GeluidsMixer: ObservableObject {
    private let engine = AVAudioEngine()
    private var nodes: [String: AVAudioSourceNode] = [:]
    private var generators: [String: GeluidGenerator] = [:]

    @Published private(set) var actieveOpties: Set<String> = []
    @Published var volumes: [String: Float] = [:]
    /// Speelt nu de "Voor jou"-mix van de leeftijdsgroep (altijd gratis, ook met premium-lagen).
    @Published private(set) var voorJouActief = false
    /// Voorproef van een vergrendeld geluid: speelt maximaal `voorproefDuur` seconden en stopt dan vanzelf.
    @Published private(set) var voorproefID: String?
    @Published private(set) var voorproefEinde: Date?
    static let voorproefDuur: TimeInterval = 30
    private var voorproefTaak: Task<Void, Never>?

    private var maximaalVolume: Float = 1.0

    init() {
        let sessie = AVAudioSession.sharedInstance()
        try? sessie.setCategory(.playback, mode: .default, options: [.mixWithOthers])
        try? sessie.setActive(true)

        let centrum = NotificationCenter.default
        // Na een telefoontje, wekker of Siri het geluid weer hervatten (#6).
        centrum.addObserver(forName: AVAudioSession.interruptionNotification, object: sessie, queue: .main) { [weak self] melding in
            guard let info = melding.userInfo,
                  let ruw = info[AVAudioSessionInterruptionTypeKey] as? UInt,
                  AVAudioSession.InterruptionType(rawValue: ruw) == .ended else { return }
            let opties = AVAudioSession.InterruptionOptions(rawValue: info[AVAudioSessionInterruptionOptionKey] as? UInt ?? 0)
            if opties.contains(.shouldResume) { self?.hervat() }
        }
        // Wisseling van audio-route (koptelefoon, Bluetooth) stopt de engine.
        centrum.addObserver(forName: .AVAudioEngineConfigurationChange, object: engine, queue: .main) { [weak self] _ in
            self?.hervat()
        }
    }

    private func hervat() {
        guard !actieveOpties.isEmpty, !engine.isRunning else { return }
        try? AVAudioSession.sharedInstance().setActive(true)
        try? engine.start()
    }

    func stelMaximaalVolumeIn(_ waarde: Float) {
        maximaalVolume = waarde
        for (id, volume) in volumes {
            volumes[id] = min(volume, waarde)
        }
    }

    func zetVolume(voor optie: GeluidOptie, naar waarde: Float) {
        let begrensd = min(waarde, maximaalVolume)
        volumes[optie.id] = begrensd
    }

    func isActief(_ optie: GeluidOptie) -> Bool {
        actieveOpties.contains(optie.id)
    }

    /// Slechts één geluid tegelijk actief: een nieuwe keuze stopt eerst alle
    /// andere lagen, zodat altijd de laatste keuze overblijft.
    func schakel(_ optie: GeluidOptie) {
        stopVoorproefTimer()
        if voorJouActief {
            // Na de "Voor jou"-mix: lagen weer op het standaardvolume laten starten.
            let mixLagen = actieveOpties
            stopAlles()
            for id in mixLagen { volumes[id] = nil }
            startLaag(optie)
            return
        }
        if isActief(optie) {
            stopLaag(id: optie.id)
        } else {
            for id in Array(actieveOpties) {
                stopLaag(id: id)
            }
            startLaag(optie)
        }
    }

    /// Start de "Voor jou"-mix: stopt wat er speelt en start alle lagen tegelijk,
    /// elk op het eigen volume (begrensd door de leeftijdslimiet).
    func speelVoorJou(_ mix: VoorJouMix) {
        stopVoorproefTimer()
        for id in Array(actieveOpties) { stopLaag(id: id) }
        for laag in mix.lagen {
            guard let optie = GeluidBibliotheek.optie(id: laag.id) else { continue }
            volumes[optie.id] = min(laag.volume, maximaalVolume)
            startLaag(optie)
        }
        voorJouActief = !actieveOpties.isEmpty
    }

    private func startLaag(_ optie: GeluidOptie) {
        let generator = GeluidGeneratorFabriek.maak(voor: optie)
        generators[optie.id] = generator
        if volumes[optie.id] == nil {
            volumes[optie.id] = min(0.7, maximaalVolume)
        }

        let format = engine.mainMixerNode.outputFormat(forBus: 0)
        let sampleRate = format.sampleRate

        let node = AVAudioSourceNode { [weak self, weak generator] _, _, frameCount, audioBufferList -> OSStatus in
            guard let generator = generator else { return noErr }
            let volume = self?.volumes[optie.id] ?? 0
            let buffers = UnsafeMutableAudioBufferListPointer(audioBufferList)
            for frame in 0..<Int(frameCount) {
                let sample = generator.volgendeSample(sampleRate: sampleRate) * volume
                for buffer in buffers {
                    let bufferPointer = UnsafeMutableBufferPointer<Float>(buffer)
                    bufferPointer[frame] = sample
                }
            }
            return noErr
        }

        engine.attach(node)
        engine.connect(node, to: engine.mainMixerNode, format: format)
        nodes[optie.id] = node

        if !engine.isRunning {
            try? engine.start()
        }
        actieveOpties.insert(optie.id)
    }

    private func stopLaag(id: String) {
        guard let node = nodes[id] else { return }
        engine.disconnectNodeOutput(node)
        engine.detach(node)
        nodes[id] = nil
        generators[id] = nil
        actieveOpties.remove(id)

        if actieveOpties.isEmpty {
            voorJouActief = false
            engine.stop()
        }
    }

    /// Speelt een (premium-)geluid 30 seconden als voorproef; nog eens tikken stopt hem.
    @MainActor
    func schakelVoorproef(_ optie: GeluidOptie) {
        if voorproefID == optie.id {
            stopAlles()
            return
        }
        if isActief(optie) { stopVoorproefTimer() } else { schakel(optie) }
        voorproefID = optie.id
        voorproefEinde = Date().addingTimeInterval(Self.voorproefDuur)
        voorproefTaak = Task { [weak self] in
            try? await Task.sleep(for: .seconds(Self.voorproefDuur))
            guard !Task.isCancelled, let self, self.voorproefID == optie.id else { return }
            self.stopAlles()
        }
    }

    private func stopVoorproefTimer() {
        voorproefTaak?.cancel()
        voorproefTaak = nil
        voorproefID = nil
        voorproefEinde = nil
    }

    func stopAlles() {
        stopVoorproefTimer()
        for id in Array(actieveOpties) {
            guard let node = nodes[id] else { continue }
            engine.disconnectNodeOutput(node)
            engine.detach(node)
        }
        nodes.removeAll()
        generators.removeAll()
        actieveOpties.removeAll()
        voorJouActief = false
        engine.stop()
    }
}

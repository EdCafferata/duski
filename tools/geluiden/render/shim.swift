// Alleen voor de command-line renderer: de app definieert deze zelf.
protocol GeluidGenerator: AnyObject { func volgendeSample(sampleRate: Double) -> Float }
enum RuisKleur: String, Codable { case wit, roze, bruin, grijs, blauw }

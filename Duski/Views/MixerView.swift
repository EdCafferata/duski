import SwiftUI

/// Hoofdscherm: kies losse geluidslagen en mix ze, elk met een eigen volume —
/// zelfde interactiepatroon als de meeste succesvolle slaap-apps (Noisli,
/// BetterSleep; zie onderzoek/02_muziek_en_geluidscategorieen.md).
struct MixerView: View {
    let leeftijdsGroep: LeeftijdsGroep
    let onWijzigGroep: () -> Void

    @StateObject private var mixer = GeluidsMixer()
    @StateObject private var slaapTimer = SlaapTimer()
    @StateObject private var abonnement = AbonnementManager()
    @State private var toontPremium = Self.startMetPaywall
    @State private var toontScreensaver = false
    @State private var toontVeiligheidsBanner = true
    @State private var zoekTekst = ""
    @State private var favorieten = Favorieten.laad()
    @Environment(\.dynamicTypeSize) private var tekstgrootte

    /// Alleen in Debug: `-toonPaywall` als launch-argument opent direct de paywall
    /// (voor review-screenshots via `simctl launch`, zonder UI-automatisering).
    private static var startMetPaywall: Bool {
        #if DEBUG
        ProcessInfo.processInfo.arguments.contains("-toonPaywall")
        #else
        false
        #endif
    }

    var body: some View {
        NavigationStack {
            ScrollViewReader { scroller in
            ScrollView {
                if !zoekTekst.trimmingCharacters(in: .whitespaces).isEmpty {
                    zoekResultaten
                } else {
                VStack(alignment: .leading, spacing: 28) {
                    if leeftijdsGroep == .baby && toontVeiligheidsBanner {
                        VeiligheidsBanner(onVerlopen: {
                            withAnimation { toontVeiligheidsBanner = false }
                        })
                        .transition(.opacity.combined(with: .move(edge: .top)))
                    }

                    VoorJouKaart(groep: leeftijdsGroep, mixer: mixer)

                    // Direct onder "Voor jou" zodat je niet hoeft te scrollen (#7).
                    SlaapTimerKaart(
                        timer: slaapTimer,
                        mixer: mixer,
                        toontScreensaverKnop: !mixer.actieveOpties.isEmpty,
                        onScreensaver: { toontScreensaver = true }
                    )
                    .id("timer")

                    if !favorieteOpties.isEmpty {
                        geluidRij(titel: String(localized: "Favorieten"), emoji: "⭐️", opties: favorieteOpties)
                            .id("favorieten")
                    }

                    ForEach(GeluidBibliotheek.rijen) { rij in
                        geluidRij(titel: rij.titel, emoji: rij.emoji, opties: rij.opties)
                            .id(rij.id)
                    }
                }
                .padding()
                }
            }
            .searchable(text: $zoekTekst, prompt: Text("Zoek in \(GeluidBibliotheek.alleOpties.count) geluiden"))
            .task {
                // Alleen in Debug: startsituaties voor screenshots (zie Demo).
                if Demo.aan("demoVoorJou") { mixer.speelVoorJou(VoorJouMix.voor(leeftijdsGroep)) }
                if let id = Demo.tekst("demoGeluid"), let optie = GeluidBibliotheek.optie(id: id) { mixer.schakel(optie) }
                if let id = Demo.tekst("demoVoorproef"), let optie = GeluidBibliotheek.optie(id: id) { mixer.schakelVoorproef(optie) }
                if let minuten = Demo.tekst("demoTimer").flatMap(Int.init) {
                    slaapTimer.start(minuten: minuten, mixer: mixer)
                    try? await Task.sleep(for: .seconds(0.6))
                    scroller.scrollTo("timer", anchor: .center)
                }
                if Demo.tekst("demoScreensaver") != nil { toontScreensaver = true }
                if let tekst = Demo.tekst("demoZoek") { zoekTekst = tekst }
                if let rij = Demo.tekst("demoRij") {
                    try? await Task.sleep(for: .seconds(0.6))
                    scroller.scrollTo(rij, anchor: .top)
                }
            }
            }
            .navigationTitle(Text(verbatim: "\(leeftijdsGroep.emoji) \(leeftijdsGroep.titel)"))
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    if !abonnement.heeftPremium {
                        Button("Premium") { toontPremium = true }
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Wijzig", action: {
                        mixer.stopAlles()
                        onWijzigGroep()
                    })
                }
            }
        }
        // 65+: standaard wat grotere letters en knoppen (wie zelf al groter heeft, houdt dat).
        .environment(\.dynamicTypeSize, leeftijdsGroep == .oudere ? max(tekstgrootte, .xLarge) : tekstgrootte)
        .onAppear {
            mixer.stelMaximaalVolumeIn(leeftijdsGroep.maximaalVolume)
        }
        .task(id: mixer.actieveOpties.isEmpty) {
            // Minstens 20 minuten ononderbroken geluid telt als geslaagde sessie.
            guard !mixer.actieveOpties.isEmpty else { return }
            try? await Task.sleep(for: .seconds(BeoordelingsVerzoek.minutenVoorGeslaagdeSessie * 60))
            guard !Task.isCancelled else { return }
            BeoordelingsVerzoek.registreerGeslaagdeSessie()
        }
        .onChange(of: abonnement.heeftPremium) { _, heeftPremium in
            // Stopt een lopend premium-geluid zodra het abonnement verloopt
            // (bv. opgezegd terwijl de app op de achtergrond draaide).
            // De "Voor jou"-mix is altijd gratis en mag doorspelen.
            guard !heeftPremium, !mixer.voorJouActief else { return }
            for id in mixer.actieveOpties {
                if GeluidBibliotheek.optie(id: id)?.isPremium == true {
                    mixer.stopAlles()
                    break
                }
            }
        }
        .sheet(isPresented: $toontPremium) {
            PremiumView(abonnement: abonnement)
        }
        .fullScreenCover(isPresented: $toontScreensaver) {
            ScreensaverKiezerView(onSluiten: { toontScreensaver = false }, startOptieID: Demo.tekst("demoScreensaver"))
        }
    }
}

extension MixerView {
    private var favorieteOpties: [GeluidOptie] { favorieten.compactMap(GeluidBibliotheek.optie(id:)) }

    private func schakelFavoriet(_ optie: GeluidOptie) {
        if let i = favorieten.firstIndex(of: optie.id) { favorieten.remove(at: i) } else { favorieten.insert(optie.id, at: 0) }
        Favorieten.bewaar(favorieten)
    }

    private func tegel(_ optie: GeluidOptie) -> some View {
        GeluidTegel(
            optie: optie,
            mixer: mixer,
            vergrendeld: optie.isPremium && !abonnement.heeftPremium,
            isFavoriet: favorieten.contains(optie.id),
            onVergrendeldTikken: { toontPremium = true },
            onFavoriet: { schakelFavoriet(optie) }
        )
    }

    private func geluidRij(titel: String, emoji: String, opties: [GeluidOptie]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(verbatim: "\(emoji) \(titel)")
                    .font(.title3.weight(.semibold))
                Text(verbatim: "\(opties.count)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(alignment: .top, spacing: 12) {
                    ForEach(opties) { optie in tegel(optie) }
                }
                .padding(.horizontal, 2)
            }
        }
    }

    private var zoekResultaten: some View {
        let treffers = GeluidBibliotheek.zoek(zoekTekst)
        return VStack(alignment: .leading, spacing: 12) {
            if treffers.isEmpty {
                Text("Geen geluiden gevonden")
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 40)
            } else {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 104), spacing: 12)], spacing: 12) {
                    ForEach(treffers) { optie in tegel(optie) }
                }
            }
        }
        .padding()
    }
}

/// Eén tegel voor een geluidslaag: aan/uit + volumeslider zodra actief.
/// Premium-geluiden tonen een slotje en openen de paywall in plaats van te spelen.
private struct GeluidTegel: View {
    let optie: GeluidOptie
    @ObservedObject var mixer: GeluidsMixer
    let vergrendeld: Bool
    let isFavoriet: Bool
    let onVergrendeldTikken: () -> Void
    let onFavoriet: () -> Void

    private let breedte: CGFloat = 104

    var body: some View {
        let actief = !vergrendeld && mixer.isActief(optie)
        let voorproef = vergrendeld && mixer.voorproefID == optie.id

        VStack(spacing: 7) {
            Button {
                if vergrendeld {
                    onVergrendeldTikken()
                } else {
                    mixer.schakel(optie)
                }
            } label: {
                VStack(spacing: 4) {
                    ZStack(alignment: .topTrailing) {
                        Text(optie.emoji).font(.system(size: 24))
                        if isFavoriet {
                            Image(systemName: "star.fill")
                                .font(.system(size: 9))
                                .foregroundStyle(.yellow)
                                .offset(x: -30, y: -4)
                        }
                        if vergrendeld {
                            Image(systemName: "lock.fill")
                                .font(.system(size: 10))
                                .foregroundStyle(.secondary)
                                .offset(x: 8, y: -4)
                        }
                    }
                    Text(optie.titel)
                        .font(.caption2.weight(.medium))
                        .lineLimit(2)
                        .multilineTextAlignment(.center)
                        .minimumScaleFactor(0.7)
                        .frame(height: 28)
                }
                .frame(width: breedte)
                .padding(.horizontal, 4)
                .padding(.vertical, 10)
                .opacity(vergrendeld && !voorproef ? 0.6 : 1)
            }
            .buttonStyle(.plain)
            .contextMenu {
                Button(action: onFavoriet) {
                    if isFavoriet {
                        Label("Verwijderen uit favorieten", systemImage: "star.slash")
                    } else {
                        Label("Toevoegen aan favorieten", systemImage: "star")
                    }
                }
            }

            // Ook vrije tegels reserveren de ruimte van de knop: een rij (LazyHStack) krijgt de
            // hoogte van de eerste tegel, en die is meestal gratis; anders vallen knoppen weg.
            if vergrendeld {
                VoorproefKnop(optie: optie, mixer: mixer)
                    .padding(.bottom, 8)
            } else if !actief {
                VoorproefKnop(optie: optie, mixer: mixer)
                    .padding(.bottom, 8)
                    .hidden()
            }

            if actief {
                Slider(
                    value: Binding(
                        get: { mixer.volumes[optie.id] ?? 0.7 },
                        set: { mixer.zetVolume(voor: optie, naar: $0) }
                    ),
                    in: 0...1
                )
                .frame(width: breedte - 14)
                .padding(.bottom, 6)
            }
        }
        .frame(width: breedte)
        .background(actief || voorproef ? AnyShapeStyle(.tint.opacity(0.25)) : AnyShapeStyle(.thinMaterial), in: .rect(cornerRadius: 14))
    }
}

/// Knop onder een vergrendeld geluid: 30 seconden gratis luisteren, met aftellen.
private struct VoorproefKnop: View {
    let optie: GeluidOptie
    @ObservedObject var mixer: GeluidsMixer

    var body: some View {
        let speelt = mixer.voorproefID == optie.id
        Button {
            mixer.schakelVoorproef(optie)
        } label: {
            HStack(spacing: 4) {
                Image(systemName: speelt ? "stop.fill" : "play.fill")
                    .font(.system(size: 9))
                if speelt, let einde = mixer.voorproefEinde {
                    TimelineView(.periodic(from: .now, by: 1)) { context in
                        Text(verbatim: "\(max(0, Int(einde.timeIntervalSince(context.date).rounded(.up)))) s")
                            .monospacedDigit()
                    }
                } else {
                    Text(verbatim: "\(Int(GeluidsMixer.voorproefDuur)) s")
                }
            }
            .font(.caption2.weight(.semibold))
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(.tint.opacity(speelt ? 0.35 : 0.15), in: .capsule)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(speelt ? Text("Voorproef stoppen") : Text("Voorproef van 30 seconden"))
    }
}

#Preview {
    MixerView(leeftijdsGroep: .volwassene, onWijzigGroep: {})
}

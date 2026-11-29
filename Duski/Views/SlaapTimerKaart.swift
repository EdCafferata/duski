import SwiftUI

/// Kaart op het mixer-scherm (direct onder "Voor jou") waarmee je een sleeptimer instelt.
struct SlaapTimerKaart: View {
    @ObservedObject var timer: SlaapTimer
    @ObservedObject var mixer: GeluidsMixer
    var toontScreensaverKnop: Bool = false
    var onScreensaver: () -> Void = {}

    private let opties = [15, 30, 45, 60, 90]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // De screensaver-knop staat in de titelregel, zodat de rij eronder
            // ook op een iPhone SE/mini ruimte heeft voor 5 tijden + "Altijd aan" (#7).
            HStack {
                Text("Sleeptimer")
                    .font(.title3.weight(.semibold))
                Spacer()
                if toontScreensaverKnop {
                    Button(action: onScreensaver) {
                        Image(systemName: "moon.stars.fill")
                            .font(.system(size: 18))
                            .foregroundStyle(.indigo)
                            .frame(width: 44, height: 44)
                            .background(Color.indigo.opacity(0.18), in: .circle)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(Text("Screensaver"))
                }
            }

            if timer.resterendeSeconden != nil || timer.isAltijdAan {
                HStack {
                    if let resterend = timer.resterendeSeconden {
                        Text(tijdText(resterend))
                            .font(.system(.title2, design: .rounded, weight: .bold))
                            .monospacedDigit()
                    } else {
                        Label("Altijd aan", systemImage: "infinity")
                            .font(.system(.title3, design: .rounded, weight: .bold))
                    }
                    Spacer()
                    Button("Stop", role: .destructive) { timer.stop() }
                }
                .padding()
                .background(.thinMaterial, in: .rect(cornerRadius: 18))
            } else {
                HStack(spacing: 10) {
                    ForEach(opties, id: \.self) { minuten in
                        Button {
                            timer.start(minuten: minuten, mixer: mixer)
                        } label: {
                            VStack(spacing: 0) {
                                Text("\(minuten)")
                                    .font(.system(.body, design: .rounded, weight: .bold))
                                Text("min")
                                    .font(.caption2)
                            }
                            .rondeKnop(achtergrond: Color(.systemGray5))
                        }
                        .buttonStyle(.plain)
                    }

                    Button {
                        timer.startAltijdAan()
                    } label: {
                        Image(systemName: "infinity")
                            .font(.system(.title3, design: .rounded, weight: .bold))
                            .foregroundStyle(.white)
                            .rondeKnop(achtergrond: .red)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(Text("Altijd aan"))
                    .accessibilityHint(Text("Speelt de hele nacht door, zonder uitfaden of automatische stop"))
                }
            }
        }
    }

    private func tijdText(_ seconden: Int) -> String {
        String(format: "%02d:%02d", seconden / 60, seconden % 60)
    }
}

private extension View {
    func rondeKnop(achtergrond: Color) -> some View {
        frame(minWidth: 44, maxWidth: 60, minHeight: 44, maxHeight: 60)
            .aspectRatio(1, contentMode: .fit)
            .background(achtergrond, in: .circle)
    }
}

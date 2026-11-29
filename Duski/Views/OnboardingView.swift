import SwiftUI

/// Eerste scherm: kies je leeftijdsgroep. Bepaalt content en veiligheidsgrenzen
/// (bv. volumelimiet bij Baby, zie onderzoek/00_PRODUCTCONCEPT.md).
struct OnboardingView: View {
    let onGekozen: (LeeftijdsGroep) -> Void

    var body: some View {
        VStack(spacing: 32) {
            VStack(spacing: 12) {
                Image("DuskiLogo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 96, height: 96)
                    .clipShape(.rect(cornerRadius: 22))

                Text("Duski")
                    .font(.system(.largeTitle, design: .rounded, weight: .bold))
                Text("Voor wie is dit toestel?")
                    .font(.title3)
                    .foregroundStyle(.secondary)
            }
            .padding(.top, 24)

            VStack(spacing: 14) {
                ForEach(LeeftijdsGroep.allCases) { groep in
                    Button {
                        onGekozen(groep)
                    } label: {
                        HStack {
                            Text(groep.emoji).font(.title2)
                            Text(groep.titel).font(.headline)
                            Spacer()
                        }
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(.thinMaterial, in: .rect(cornerRadius: 20))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 24)

            // Spacer + link zonder de VStack-spacing van 32, anders past het
            // scherm niet meer op een iPhone SE (667 pt).
            VStack(spacing: 0) {
            Spacer(minLength: 8)

            // Handmatige beoordeelknop (#1), sinds #7 hier i.p.v. onderaan de mixer.
            // Apple raadt voor een knop de write-review-link aan; de automatische
            // vraag (requestReview) blijft in ContentView/BeoordelingsVerzoek.
            Link(destination: URL(string: "https://apps.apple.com/app/id6806373286?action=write-review")!) {
                Label("Beoordeel Duski", systemImage: "star")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
            .tint(.secondary)
            .padding(.bottom, 8)
            }
        }
    }
}

#Preview {
    OnboardingView(onGekozen: { _ in })
}

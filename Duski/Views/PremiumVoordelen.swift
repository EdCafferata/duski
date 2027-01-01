import SwiftUI

/// De drie concrete voordelen van Premium, bovenaan de paywall.
struct PremiumVoordelen: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label("Alle \(GeluidBibliotheek.alleOpties.count) geluiden", systemImage: "checkmark.circle.fill")
            Label("\(GeluidBibliotheek.aantalMixen) kant-en-klare mixen", systemImage: "checkmark.circle.fill")
            Label("Geen account, geen advertenties", systemImage: "checkmark.circle.fill")
        }
        .font(.subheadline)
        .symbolRenderingMode(.hierarchical)
    }
}

#Preview {
    PremiumVoordelen()
}

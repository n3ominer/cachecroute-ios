import SwiftUI

/// Écran « rejoindre une maison » avec le pavé numérique (jamais le clavier système).
///
/// 🎁 FOURNI (étape 8) — à copier dans `Cachecroute/Features/House/` quand `JoinHouseModel`
/// est écrit.
///
/// PÉDAGO — relisez cette vue : elle ne contient AUCUNE règle. Elle branche les touches du pavé sur
/// les méthodes du modèle et affiche trois propriétés. `.errorShake(model.shakeTrigger)` réagit à
/// la variation du compteur. Le bloc de message a une hauteur réservée (`minHeight: 24`) : afficher
/// l'erreur ne fait pas sauter la mise en page.
struct JoinHouseView: View {
    let repository: HouseRepository
    @State private var model: JoinHouseModel

    init(repository: HouseRepository) {
        self.repository = repository
        _model = State(initialValue: JoinHouseModel(repository: repository))
    }

    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: Spacing.sm) {
                Text("Entrez le code")
                    .font(.ccHeadlineMedium)
                    .foregroundStyle(CCColor.onBackground)
                Text("Le code à 4 chiffres partagé par votre coloc.")
                    .font(.ccBodyLarge)
                    .foregroundStyle(CCColor.onSurfaceVariant)
                    .multilineTextAlignment(.center)

                PinRow(code: model.code, hasError: model.hasError)
                    .errorShake(model.shakeTrigger)
                    .padding(.top, Spacing.xl)

                // Hauteur réservée au message : aucun saut de mise en page.
                Group {
                    if model.hasError {
                        Label("Ce code ne correspond à aucune maison.", systemImage: "exclamationmark.triangle")
                            .font(.ccBodyMedium)
                            .foregroundStyle(CCColor.error)
                            .accessibilityAddTraits(.isStaticText)
                    }
                }
                .frame(minHeight: 24)
                .padding(.top, Spacing.sm)
            }
            .padding(.horizontal, Spacing.lg)
            .padding(.top, Spacing.lg)

            Spacer()

            NumericKeypad(
                onDigit: { model.onDigit($0) },
                onBackspace: { model.onBackspace() },
                onConfirm: { Task { await model.validate() } },
                confirmEnabled: model.isComplete
            )
            .padding(.bottom, Spacing.xl)
        }
        .background(CCColor.background)
        .navigationTitle("Rejoindre")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack { JoinHouseView(repository: InMemoryHouseRepository()) }
}

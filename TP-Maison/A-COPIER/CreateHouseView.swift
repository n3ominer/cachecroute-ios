import SwiftUI

/// Écran « créer une maison » : nom (focus auto, compteur n/30), CTA en bas désactivé si vide.
///
/// 🎁 FOURNI (étape 8) — à copier dans `Cachecroute/Features/House/` quand `CreateHouseModel`
/// est écrit. Avant, le projet ne compilera pas : la vue appelle `model.name`, `model.canCreate`
/// et `model.create()`.
///
/// PÉDAGO — le patron `@State private var model` + `init` : la vue POSSÈDE son modèle, créé une
/// seule fois et conservé entre les recompositions. C'est l'équivalent de `by hiltViewModel()`
/// côté Android ; ici l'injection est manuelle et explicite (le repository arrive par le haut).
struct CreateHouseView: View {
    let repository: HouseRepository
    let onCreated: (House) -> Void
    @State private var model: CreateHouseModel
    @FocusState private var nameFocused: Bool

    init(repository: HouseRepository, onCreated: @escaping (House) -> Void) {
        self.repository = repository
        self.onCreated = onCreated
        _model = State(initialValue: CreateHouseModel(repository: repository))
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: Spacing.md) {
                    Illustration("obj_maison", size: 140)
                        .padding(.top, Spacing.md)
                    Text("Comment s'appelle votre maison ?")
                        .font(.ccHeadlineMedium)
                        .foregroundStyle(CCColor.onBackground)
                        .multilineTextAlignment(.center)
                    Text("Un petit nom qui parle à toute la coloc.")
                        .font(.ccBodyLarge)
                        .foregroundStyle(CCColor.onSurfaceVariant)
                        .multilineTextAlignment(.center)
                    CCTextField(label: "Nom de la maison", text: $model.name, systemImage: "house",
                                supportingText: "\(model.name.count) / \(CreateHouseModel.maxName)")
                        .focused($nameFocused)
                        .padding(.top, Spacing.sm)
                }
                .padding(.horizontal, Spacing.lg)
            }
            CCButton("Créer la maison", fillWidth: true, height: Dimens.buttonHeightHero) {
                Task { if let house = await model.create() { onCreated(house) } }
            }
            .disabled(!model.canCreate)
            .opacity(model.canCreate ? 1 : 0.5)
            .padding(Spacing.lg)
        }
        .background(CCColor.background)
        .navigationTitle("Nouvelle maison")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { nameFocused = true }
    }
}

#Preview {
    NavigationStack { CreateHouseView(repository: InMemoryHouseRepository(), onCreated: { _ in }) }
}

import SwiftUI

/// Écran « maison créée » : illustration, code à 4 tuiles, Copier / Partager, CTA « Accéder au stock ».
///
/// 🎁 FOURNI (étape 8) — à copier dans `Cachecroute/Features/House/` quand `HouseCreatedModel`
/// est écrit.
///
/// PÉDAGO — intégration iOS native : presse-papiers (`UIPasteboard`) et feuille de partage
/// (`ShareLink`, offerte par le système). « Accéder au stock » appelle `model.enterHouse(house)` :
/// la maison devient courante → `RootModel` rebascule vers l'accueil. Noter aussi
/// `.navigationBarBackButtonHidden(true)` : on ne revient pas en arrière depuis un écran de succès.
struct HouseCreatedView: View {
    let house: House
    let repository: HouseRepository
    @State private var model: HouseCreatedModel
    @State private var showCopied = false

    init(house: House, repository: HouseRepository) {
        self.house = house
        self.repository = repository
        _model = State(initialValue: HouseCreatedModel(repository: repository))
    }

    var body: some View {
        ScrollView {
            VStack(spacing: Spacing.md) {
                Illustration("ill_success", size: Dimens.illustrationScene)
                Text("Maison créée !")
                    .font(.ccHeadlineLarge)
                    .foregroundStyle(CCColor.onBackground)
                Text("Partagez ce code pour inviter « \(house.name) ».")
                    .font(.ccBodyLarge)
                    .foregroundStyle(CCColor.onSurfaceVariant)
                    .multilineTextAlignment(.center)

                VStack(spacing: Spacing.smPlus) {
                    Text("CODE D'INVITATION")
                        .font(.ccLabelSmall)
                        .foregroundStyle(CCColor.onPrimaryContainer)
                    PinRow(code: house.code)
                }
                .padding(Spacing.md)
                .frame(maxWidth: .infinity)
                .background(CCColor.primaryContainer, in: RoundedRectangle(cornerRadius: CornerRadius.large))

                HStack(spacing: Spacing.md) {
                    CCButton("Copier", kind: .outlined, systemImage: "doc.on.doc", fillWidth: true) {
                        UIPasteboard.general.string = house.code
                        showCopied = true
                    }
                    ShareLink(item: "Rejoins notre coloc sur CacheCroûte avec le code \(house.code)") {
                        Label("Partager", systemImage: "square.and.arrow.up")
                            .font(.ccLabelLarge)
                            .frame(maxWidth: .infinity)
                            .frame(height: Dimens.buttonHeight)
                            .foregroundStyle(CCColor.onPrimaryContainer)
                            .background(CCColor.primaryContainer, in: Capsule())
                    }
                }

                CCButton("Accéder au stock", fillWidth: true, height: Dimens.buttonHeightHero) {
                    model.enterHouse(house)
                }
                .padding(.top, Spacing.sm)
            }
            .padding(.horizontal, Spacing.lg)
        }
        .background(CCColor.background)
        .navigationBarBackButtonHidden(true)
        .alert("Code copié", isPresented: $showCopied) {
            Button("OK", role: .cancel) {}
        }
    }
}

#Preview {
    NavigationStack {
        HouseCreatedView(house: House(id: "4827", name: "Coloc des Lilas", code: "4827"),
                         repository: InMemoryHouseRepository())
    }
}

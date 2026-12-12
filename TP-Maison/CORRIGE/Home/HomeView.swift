import SwiftUI

/// Accueil (placeholder) : « Bonjour {pseudo} », nom et code de la maison, et déconnexion
/// (avec confirmation). Les onglets Stock/Courses/Chat/Réglages sont hors périmètre.
struct HomeView: View {
    let authService: AuthService
    let houseRepository: HouseRepository
    @State private var model: HomeModel
    @State private var showLogoutDialog = false

    init(authService: AuthService, houseRepository: HouseRepository) {
        self.authService = authService
        self.houseRepository = houseRepository
        _model = State(initialValue: HomeModel(authService: authService, houseRepository: houseRepository))
    }

    var body: some View {
        VStack(spacing: Spacing.sm) {
            Text("Bonjour \(model.displayName ?? "") 👋")
                .font(.ccHeadlineLarge)
                .foregroundStyle(CCColor.onBackground)
                .multilineTextAlignment(.center)

            if let house = model.house {
                Text(house.name)
                    .font(.ccTitleLarge)
                    .foregroundStyle(CCColor.onBackground)
                Text("Code · \(house.code)")
                    .font(.ccBodyMedium)
                    .foregroundStyle(CCColor.onSurfaceVariant)
            }

            Text("Votre espace coloc arrive bientôt.")
                .font(.ccBodyLarge)
                .foregroundStyle(CCColor.onSurfaceVariant)
                .multilineTextAlignment(.center)
                .padding(.top, Spacing.sm)

            CCButton("Se déconnecter", kind: .outlinedError,
                     systemImage: "rectangle.portrait.and.arrow.right") {
                showLogoutDialog = true
            }
            .padding(.top, Spacing.xl)
        }
        .padding(.horizontal, Spacing.lg)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(CCColor.background)
        .confirmationDialog("Se déconnecter ?", isPresented: $showLogoutDialog, titleVisibility: .visible) {
            Button("Se déconnecter", role: .destructive) { model.signOut() }
            Button("Annuler", role: .cancel) {}
        } message: {
            Text("Vous devrez saisir à nouveau vos identifiants.")
        }
    }
}

#Preview("Accueil") {
    HomeView(authService: FakeAuthService(), houseRepository: InMemoryHouseRepository())
}

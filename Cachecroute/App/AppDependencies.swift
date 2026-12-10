import Foundation

/// Racine de composition (« composition root ») : le SEUL endroit qui fabrique et câble les
/// services de l'app.
///
/// PÉDAGO : équivalent iOS des modules Hilt, mais explicite. Côté Android on écrivait un
/// `@Module` avec `@Binds` (l'interface → l'implémentation) et `@Provides` (la source d'aléa) ;
/// ici on écrit le câblage à la main, et c'est tout l'intérêt : la CASCADE est lisible en une
/// ligne, sans génération de code.
///
///     HouseRepository  ←  InMemoryHouseRepository  ←  HouseCodeGenerator  ←  RandomNumberGenerator
///
/// Les écrans, eux, ne dépendent que des PROTOCOLES : ils ignorent quel moteur est derrière.
/// Et dans les tests ? On n'utilise pas ce fichier du tout : on fabrique les faux à la main.
@MainActor
final class AppDependencies {
    let onboardingStore: OnboardingStore
    let authService: AuthService
    let houseRepository: HouseRepository

    init(
        onboardingStore: OnboardingStore? = nil,
        authService: AuthService? = nil,
        houseRepository: HouseRepository? = nil
    ) {
        self.onboardingStore = onboardingStore ?? UserDefaultsOnboardingStore()
        self.authService = authService ?? FakeAuthService()

        // TODO(TP-4) : rendre la cascade EXPLICITE une fois les étapes 2 et 3 terminées :
        //                  ?? InMemoryHouseRepository(codeGenerator: HouseCodeGenerator(rng: SystemRandomNumberGenerator()))
        //              Puis répondez à la question : pourquoi une SEULE instance pour toute
        //              l'app ? (indice : le repository porte l'état de session maison ; avec deux
        //              instances, `RootModel` et `HomeModel` ne verraient pas la même maison.
        //              C'est ce que garantissait `@Singleton` côté Android.)
        self.houseRepository = houseRepository ?? InMemoryHouseRepository()
    }
}

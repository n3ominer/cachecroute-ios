import Foundation

/// Racine de composition (« composition root ») : le SEUL endroit qui fabrique et câble les
/// services de l'app.
///
/// PÉDAGO : équivalent iOS des modules Hilt. On y lit la CASCADE de dépendances de la maison :
///
///     HouseRepository  ←  InMemoryHouseRepository  ←  HouseCodeGenerator  ←  RandomNumberGenerator
///       (le protocole)        (l'implémentation)        (le générateur)         (la source d'aléa)
///
/// Côté Android, Hilt remontait cette chaîne tout seul à partir des `@Inject` ; ici on l'écrit, et
/// c'est tout l'intérêt : elle est lisible en une ligne, sans génération de code. Une SEULE
/// instance pour toute l'app — c'est ce que garantissait `@Singleton` : le repository porte l'état
/// de session maison, deux instances et `RootModel` / `HomeModel` ne verraient pas la même maison.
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
        self.houseRepository = houseRepository
            ?? InMemoryHouseRepository(codeGenerator: HouseCodeGenerator(rng: SystemRandomNumberGenerator()))
    }
}

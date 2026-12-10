import Foundation
import Observation

/// Décide de l'écran de départ. **Seul endroit** qui porte cette décision.
///
/// PÉDAGO :
///  - `startDestination` est CALCULÉE à partir de plusieurs sources observables (onboarding +
///    session + maison). C'est l'équivalent iOS du `combine(a, b, c)` d'Android : quand l'une
///    d'elles change (connexion, déconnexion, maison rejointe), la propriété se recalcule et
///    SwiftUI remplace l'écran. Un seul endroit, un tableau de vérité lisible, testable ligne
///    par ligne.
///  - La durée du splash est INJECTÉE (`splashDuration`) : en production 4 s pour laisser voir la
///    marque, et `.zero` dans les tests pour ne pas attendre. Encore le réflexe « on reçoit, on
///    ne crée pas » — appliqué au temps, qui est une dépendance comme une autre.
///
/// Tableau de vérité VISÉ à la fin du TP :
///   pas prêt ou splash encore affiché      → .loading
///   onboarding non vu                      → .onboarding
///   vu + non connecté                      → .auth
///   vu + connecté + SANS maison            → .house
///   vu + connecté + AVEC maison            → .home
@Observable
@MainActor
final class RootModel {
    @ObservationIgnored private let onboardingStore: OnboardingStore
    @ObservationIgnored private let authService: AuthService
    @ObservationIgnored private let houseRepository: HouseRepository

    private(set) var hasFinishedSplashDelay = false

    init(
        onboardingStore: OnboardingStore,
        authService: AuthService,
        houseRepository: HouseRepository,
        splashDuration: Duration = .seconds(4)
    ) {
        self.onboardingStore = onboardingStore
        self.authService = authService
        self.houseRepository = houseRepository

        // UserDefaults est lu de façon synchrone : garde le splash visible un court instant.
        // `Task.sleep` suspend cette tâche sans bloquer le thread principal.
        if splashDuration == .zero {
            hasFinishedSplashDelay = true
        } else {
            Task {
                try? await Task.sleep(for: splashDuration)
                hasFinishedSplashDelay = true
            }
        }
    }

    var startDestination: StartDestination {
        guard onboardingStore.isReady, hasFinishedSplashDelay else { return .loading }
        if !onboardingStore.hasSeenOnboarding { return .onboarding }
        if authService.currentUser == nil { return .auth }

        // ╔════════════════════════════════════════════════════════════════════════════════════╗
        // ║  ÉTAPE 8 — LA GARDE DE NAVIGATION  (étape 15 du live coding Android)               ║
        // ╚════════════════════════════════════════════════════════════════════════════════════╝
        //
        // Pour l'instant on envoie TOUJOURS l'utilisateur connecté sur l'écran de choix : c'est
        // pour cela que « Accéder au stock » et un code valide ne vous ramènent pas à l'accueil.
        //
        // TODO(TP-8) : remplacer la ligne `return .house` ci-dessous par les deux vraies lignes :
        //                  if houseRepository.currentHouse == nil { return .house }
        //                  return .home
        //              Ça ne marchera que si `currentHouse` existe dans votre protocole (étape 1).
        //
        // 💡 Remarquez ce qu'on vient de gagner : aucun écran n'appelle « navigue vers l'accueil ».
        //    `enter(_:)` et `joinHouse(code:)` changent une VALEUR, et c'est cette ligne-ci qui
        //    décide. C'est le `popUpTo(0)` d'Android — en gratuit, et sans pile à purger.
        return .house
    }

    func markOnboardingSeen() {
        onboardingStore.markSeen()
    }
}

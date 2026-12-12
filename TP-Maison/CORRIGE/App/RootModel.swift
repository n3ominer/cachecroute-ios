import Foundation
import Observation

/// Décide de l'écran de départ. **Seul endroit** qui porte cette décision.
///
/// PÉDAGO : `startDestination` fusionne TROIS sources observables (onboarding + session + maison) —
/// l'équivalent iOS du `combine(a, b, c)` d'Android. Dès que l'une change, la propriété se
/// recalcule et SwiftUI recompose. Un seul endroit, un tableau de vérité lisible, testable ligne
/// par ligne.
///
/// La durée du splash est INJECTÉE : 4 s en production, `.zero` dans les tests. Le temps est une
/// dépendance comme une autre — même réflexe que la source d'aléa du générateur de code.
///
/// Tableau de vérité :
///   pas prêt ou splash encore affiché      → .loading
///   onboarding non vu                      → .onboarding
///   vu + non connecté                      → .auth
///   vu + connecté + sans maison            → .house
///   vu + connecté + avec maison            → .home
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
        if houseRepository.currentHouse == nil { return .house }
        return .home
    }

    func markOnboardingSeen() {
        onboardingStore.markSeen()
    }
}

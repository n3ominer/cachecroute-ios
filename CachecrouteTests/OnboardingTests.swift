import Testing
import Foundation
@testable import Cachecroute

/// Faux store écrit à la main (pas de framework de mock : plus simple à lire). Sert aux tests du
/// `RootModel`.
@MainActor
final class FakeOnboardingStore: OnboardingStore {
    var isReady: Bool
    private(set) var hasSeenOnboarding: Bool

    init(seen: Bool = false, ready: Bool = true) {
        self.hasSeenOnboarding = seen
        self.isReady = ready
    }

    func markSeen() { hasSeenOnboarding = true }
}

@MainActor
struct OnboardingStoreTests {
    /// S1-01 — le store UserDefaults lit/écrit bien le drapeau (UserDefaults jetable).
    private func makeStore() -> UserDefaultsOnboardingStore {
        let suite = UserDefaults(suiteName: "test-\(UUID().uuidString)")!
        return UserDefaultsOnboardingStore(defaults: suite)
    }

    @Test func parDefautOnboardingNonVu() {
        #expect(makeStore().hasSeenOnboarding == false)
    }

    @Test func apresMarkSeenIlEstVu() {
        let store = makeStore()
        store.markSeen()
        #expect(store.hasSeenOnboarding == true)
    }
}

/// Tableau de vérité du `RootModel`.
///
/// PÉDAGO — `splashDuration: .zero` : la durée du splash est une DÉPENDANCE, donc on l'injecte.
/// En production elle vaut 4 s (le temps de voir la marque) ; dans un test on ne veut pas attendre
/// 4 s par cas. Sans cette injection, ces tests liraient `.loading` et échoueraient tous.
@MainActor
struct RootModelTests {
    private func loggedInService() async -> FakeAuthService {
        let service = FakeAuthService()
        _ = try? await service.signIn(email: "demo@cachecrout.app", password: "motdepasse1")
        return service
    }

    private func model(seen: Bool, ready: Bool = true, auth: AuthService) -> RootModel {
        RootModel(
            onboardingStore: FakeOnboardingStore(seen: seen, ready: ready),
            authService: auth,
            houseRepository: InMemoryHouseRepository(),
            splashDuration: .zero
        )
    }

    /// S1-02 — onboarding + session.
    @Test func onboardingNonVuDemarreSurOnboarding() {
        #expect(model(seen: false, auth: FakeAuthService()).startDestination == .onboarding)
    }

    @Test func vuMaisDeconnecteDemarreSurAuth() {
        #expect(model(seen: true, auth: FakeAuthService()).startDestination == .auth)
    }

    /// Connecté sans maison → écran de choix. Vrai AVANT le TP (la destination est forcée dans
    /// `RootModel`) et toujours vrai APRÈS (un `InMemoryHouseRepository` neuf n'a pas de maison
    /// courante). Le cas « connecté AVEC maison → .home » est dans `HouseTests.swift`.
    @Test func connecteSansMaisonDemarreSurHouse() async {
        #expect(model(seen: true, auth: await loggedInService()).startDestination == .house)
    }

    @Test func pasPretResteSurLoading() {
        #expect(model(seen: true, ready: false, auth: FakeAuthService()).startDestination == .loading)
    }

    @Test func markOnboardingSeenPuisNonConnecteDonneAuth() {
        let m = model(seen: false, auth: FakeAuthService())
        m.markOnboardingSeen()
        #expect(m.startDestination == .auth)
    }
}

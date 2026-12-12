import SwiftUI

/// Racine de l'interface : aiguille vers l'écran de départ décidé par `RootModel`.
///
/// PÉDAGO — navigation pilotée par l'état : le `switch` choisit la branche affichée. Se connecter,
/// se déconnecter, rejoindre une maison recalcule `startDestination` et SwiftUI remplace toute la
/// branche. Pas de pile de retour à gérer entre les grands flux : c'est le `popUpTo` d'Android,
/// en gratuit.
struct AppRootView: View {
    let dependencies: AppDependencies
    @State private var root: RootModel

    init(dependencies: AppDependencies) {
        self.dependencies = dependencies
        _root = State(initialValue: RootModel(
            onboardingStore: dependencies.onboardingStore,
            authService: dependencies.authService,
            houseRepository: dependencies.houseRepository
        ))
    }

    var body: some View {
        switch root.startDestination {
        case .loading:
            SplashView()
        case .onboarding:
            OnboardingView(onFinished: { root.markOnboardingSeen() })
        case .auth:
            AuthFlowView(authService: dependencies.authService)
        case .house:
            HouseFlowView(repository: dependencies.houseRepository)
        case .home:
            HomeView(authService: dependencies.authService,
                     houseRepository: dependencies.houseRepository)
        }
    }
}

/// Flux d'authentification : Connexion ⇄ Inscription dans une `NavigationStack`.
struct AuthFlowView: View {
    let authService: AuthService
    @State private var showSignup = false

    var body: some View {
        NavigationStack {
            LoginView(authService: authService, onNavigateToSignup: { showSignup = true })
                .navigationDestination(isPresented: $showSignup) {
                    SignupView(authService: authService)
                }
        }
    }
}

/// Routes TYPÉES du flux maison. `.created` TRANSPORTE la `House` : c'est l'équivalent d'une route
/// à arguments côté Android, mais sans sérialisation — d'où le `Hashable` sur `House`.
enum HouseRoute: Hashable {
    case create
    case created(House)
    case join
}

/// Flux maison : Choix → Créer → Succès, ou Choix → Rejoindre. `NavigationStack` + routes typées.
///
/// PÉDAGO : la navigation INTERNE se fait via `path` / `navigationDestination`. La SORTIE du flux
/// découle de l'ÉTAT : `enter(_:)` et `joinHouse(code:)` rendent `currentHouse` non-nil, `RootModel`
/// renvoie `.home`, et SwiftUI remplace toute la branche. Aucune pile à purger, aucun `popUpTo`.
struct HouseFlowView: View {
    let repository: HouseRepository
    @State private var path: [HouseRoute] = []

    var body: some View {
        NavigationStack(path: $path) {
            HouseChoiceView(
                onCreate: { path.append(.create) },
                onJoin: { path.append(.join) }
            )
            .navigationDestination(for: HouseRoute.self) { route in
                switch route {
                case .create:
                    CreateHouseView(repository: repository, onCreated: { house in
                        path.append(.created(house))
                    })
                case .created(let house):
                    HouseCreatedView(house: house, repository: repository)
                case .join:
                    JoinHouseView(repository: repository)
                }
            }
        }
    }
}

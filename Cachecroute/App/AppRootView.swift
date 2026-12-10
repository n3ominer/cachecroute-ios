import SwiftUI

/// Racine de l'interface : aiguille vers l'écran de départ décidé par `RootModel`.
///
/// PÉDAGO — navigation pilotée par l'état :
///  - Le `switch` choisit la branche affichée. Se connecter (→ `currentUser` non-nil) ou se
///    déconnecter (→ nil) recalcule `startDestination` et SwiftUI remplace toute la branche. Pas
///    de pile de retour à gérer entre les grands flux : c'est le `popUpTo` d'Android, en gratuit.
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
            // ╔════════════════════════════════════════════════════════════════════════════════╗
            // ║  ÉTAPE 9 — LE FLUX MAISON  (étapes 12 à 14 du live coding Android)             ║
            // ╚════════════════════════════════════════════════════════════════════════════════╝
            //
            // Aujourd'hui l'écran de choix s'affiche, mais ses deux fermetures sont VIDES : le clic
            // ne fait rien. C'est volontaire — à vous de brancher la navigation.
            //
            // TODO(TP-9) : remplacer la ligne ci-dessous par `HouseFlowView(repository: …)`
            //              (le squelette est en bas de ce fichier).
            HouseChoiceView(onCreate: {}, onJoin: {})
        case .home:
            HomeView(authService: dependencies.authService)
        }
    }
}

/// Flux d'authentification : Connexion ⇄ Inscription dans une `NavigationStack`.
///
/// PÉDAGO : la navigation INTERNE au flux (vers l'inscription) utilise `navigationDestination`.
/// La sortie du flux (succès) n'est PAS gérée ici : elle découle de l'état (session non-nil) qui
/// fait rebasculer `AppRootView` vers `.home`.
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

// ═══════════════════════════════════════════════════════════════════════════════════════════════
//  ÉTAPE 9 (suite) — À COMPLÉTER
//
//  Côté Android il fallait : un fichier `Routes.kt`, un `NavHost`, trois `composable(...)`, des
//  arguments de route encodés en texte, et un `popUpTo` pour nettoyer la pile. Ici, deux types.
//
//  1) LES ROUTES TYPÉES. Un `enum` `Hashable` : chaque cas est une destination, et un cas peut
//     TRANSPORTER une valeur (c'est l'équivalent d'une route à arguments, mais sans sérialisation
//     — c'est pour ça que `House` est `Hashable`).
//
//         enum HouseRoute: Hashable {
//             case create
//             case created(House)
//             case join
//         }
//
//  2) LE FLUX. Une `NavigationStack` pilotée par un chemin (`path`), et UN
//     `navigationDestination(for:)` qui traduit chaque route en écran :
//
//         struct HouseFlowView: View {
//             let repository: HouseRepository
//             @State private var path: [HouseRoute] = []
//
//             var body: some View {
//                 NavigationStack(path: $path) {
//                     HouseChoiceView(
//                         onCreate: { path.append(.create) },
//                         onJoin: { path.append(.join) }
//                     )
//                     .navigationDestination(for: HouseRoute.self) { route in
//                         switch route {
//                         case .create:
//                             CreateHouseView(repository: repository,
//                                             onCreated: { house in path.append(.created(house)) })
//                         case .created(let house):
//                             HouseCreatedView(house: house, repository: repository)
//                         case .join:
//                             JoinHouseView(repository: repository)
//                         }
//                     }
//                 }
//             }
//         }
//
//  TODO(TP-9) : copier ces deux blocs ici, les décommenter, puis brancher `HouseFlowView` dans le
//               `case .house` ci-dessus. Les trois vues (`CreateHouseView`, `HouseCreatedView`,
//               `JoinHouseView`) sont fournies dans `TP-Maison/A-COPIER/` : glissez-les dans
//               `Cachecroute/Features/House/` (Xcode les ajoute tout seul au projet).
//
//  💡 LA SORTIE DU FLUX n'est pas dans ce fichier, et c'est le point d'architecture à retenir :
//     `enter(_:)` / `joinHouse(code:)` rendent `currentHouse` non-nil → `RootModel` renvoie
//     `.home` → SwiftUI remplace TOUTE la branche. Il n'y a aucune pile à purger.
// ═══════════════════════════════════════════════════════════════════════════════════════════════

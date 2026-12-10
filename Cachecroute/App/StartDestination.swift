import Foundation

/// Écran de départ calculé au lancement (voir `RootModel`).
///
/// PÉDAGO : un `enum` Swift = un ensemble FERMÉ de cas, comme le `sealed interface` d'Android. Le
/// `switch` dessus est exhaustif (le compilateur vérifie qu'on n'oublie aucun cas) — ajoutez un
/// cas et il vous signalera tous les endroits à compléter. C'est une sécurité, pas une corvée.
enum StartDestination: Equatable {
    /// On lit encore l'état (ou le splash est encore affiché) : on garde l'écran de lancement.
    case loading
    /// Onboarding pas encore vu.
    case onboarding
    /// Onboarding vu mais utilisateur non connecté.
    case auth
    /// Connecté mais SANS maison : écran de choix créer / rejoindre.  ← le cas de ce TP
    case house
    /// Connecté et avec une maison : accueil.
    case home
}

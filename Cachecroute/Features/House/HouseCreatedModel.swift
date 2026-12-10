import Foundation
import Observation

// ╔══════════════════════════════════════════════════════════════════════════════════════════════╗
// ║  ÉTAPE 6 — LE MODÈLE « MAISON CRÉÉE »   (étape 7 du live coding Android)                     ║
// ║  Trois lignes utiles, mais c'est la clé de voûte du parcours.                                ║
// ╚══════════════════════════════════════════════════════════════════════════════════════════════╝
//
// RAPPEL — hier, en Kotlin :
//
//     @HiltViewModel
//     class HouseCreatedViewModel @Inject constructor(private val houseRepository: HouseRepository) : ViewModel() {
//         fun enterHouse(code: String) = houseRepository.enter(code)
//     }
//
// 🔑 « C'est beaucoup de cérémonie pour une ligne ? » — la question posée hier, et sa réponse :
//    l'écran a UNE action métier (activer la maison). La mettre directement dans la `View`
//    obligerait la vue à connaître le `HouseRepository` : la couche présentation parlerait à la
//    couche données sans intermédiaire. Trois lignes qui préservent la règle de dépendance, ce
//    sont trois lignes bien dépensées.
//    Un modèle peut être minuscule. Sa taille n'est pas un critère ; sa responsabilité l'est.
//
// 🎬 C'est LE point de bascule du parcours : `enter(_:)` rend la maison courante →
//    `RootModel.startDestination` passe de `.house` à `.home` → SwiftUI remplace toute la branche.
//    Personne n'écrit « navigue vers l'accueil ».

/// Écran « maison créée » : la seule action métier est d'ENTRER dans la maison qu'on vient de créer.
@Observable
@MainActor
final class HouseCreatedModel {

    // TODO(TP-6a) : le repository (privé, @ObservationIgnored) + l'init qui le reçoit.

    // TODO(TP-6b) : `func enterHouse(_ house: House)` qui délègue à `repository.enter(_:)`.
}

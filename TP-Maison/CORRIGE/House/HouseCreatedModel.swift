import Foundation
import Observation

/// Écran « maison créée » : la seule action métier est d'ENTRER dans la maison qu'on vient de créer.
///
/// PÉDAGO — « tout ça pour une ligne ? » Posez la question vous-même, la réponse est instructive :
/// l'écran a UNE action métier (activer la maison). La mettre directement dans la `View`
/// obligerait la vue à connaître le `HouseRepository` — la couche présentation parlerait à la
/// couche données sans intermédiaire. Quelques lignes qui préservent la règle de dépendance, ce
/// sont quelques lignes bien dépensées.
///
/// Un modèle peut être minuscule. Sa taille n'est pas un critère ; sa responsabilité l'est.
///
/// C'est aussi LE point de bascule du parcours : `enter(_:)` rend la maison courante →
/// `RootModel.startDestination` passe de `.house` à `.home` → SwiftUI remplace toute la branche.
/// Personne n'écrit « navigue vers l'accueil ».
@Observable
@MainActor
final class HouseCreatedModel {
    @ObservationIgnored private let repository: HouseRepository

    init(repository: HouseRepository) {
        self.repository = repository
    }

    func enterHouse(_ house: House) {
        repository.enter(house)
    }
}

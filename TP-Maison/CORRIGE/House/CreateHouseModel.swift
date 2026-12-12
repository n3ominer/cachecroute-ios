import Foundation
import Observation

/// Écran « Créer une maison » : nom (max 30 caractères) puis création → renvoie la maison créée.
///
/// PÉDAGO 1 — pas de `Channel` ici, contrairement à Android. Côté Android « maison créée → va à
/// l'écran succès » était un ÉVÉNEMENT ponctuel, donc un `Channel`. En SwiftUI, `create()` est une
/// fonction `async` qui RETOURNE la maison : la vue fait `if let house = await model.create()` puis
/// empile la route. L'événement est le retour de la fonction — plus simple, et impossible à rejouer
/// deux fois par erreur.
///
/// PÉDAGO 2 — la troncature à 30 caractères est dans le MODÈLE, pas dans le champ de saisie.
/// `didSet` observe chaque écriture de `name` et coupe ce qui dépasse. Nuance d'UX à faire voir :
/// si on REFUSAIT la saisie trop longue, coller un nom de 40 caractères ne ferait rien du tout et
/// l'utilisateur croirait l'app cassée. Là, on garde les 30 premiers : le geste a un effet visible.
/// La vue, elle, ne connaît pas la règle — elle affiche juste `name.count / maxName`.
@Observable
@MainActor
final class CreateHouseModel {
    static let maxName = 30

    @ObservationIgnored private let repository: HouseRepository

    var name = "" {
        didSet { if name.count > Self.maxName { name = String(name.prefix(Self.maxName)) } }
    }

    /// Propriété CALCULÉE : jamais désynchronisée du nom. On dérive, on ne duplique pas.
    var canCreate: Bool { !name.trimmingCharacters(in: .whitespaces).isEmpty }

    init(repository: HouseRepository) {
        self.repository = repository
    }

    func create() async -> House? {
        guard canCreate else { return nil }
        return await repository.createHouse(name: name)
    }
}

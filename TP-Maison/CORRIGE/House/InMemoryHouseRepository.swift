import Foundation
import Observation

/// Implémentation EN MÉMOIRE de la section Maison (pas de backend dans le périmètre du cours).
/// Contient la maison de démonstration « Coloc des Lilas » (code 4827) pour que « Rejoindre » soit
/// immédiatement démontrable — le pendant du compte `demo@cachecrout.app` de la séance 1.
///
/// PÉDAGO 1 — `@Observable` sur `currentHouse` = l'équivalent du `MutableStateFlow` d'Android.
/// Une écriture ici fait recalculer `RootModel.startDestination` et SwiftUI remplace l'écran.
///
/// PÉDAGO 2 — `@ObservationIgnored` sur `houses` et `codeGenerator` : ce sont des détails internes,
/// personne ne doit s'y abonner. On n'expose à l'observation que ce qui pilote l'interface.
///
/// PÉDAGO 3 — une SEULE instance pour toute l'app (fabriquée dans `AppDependencies`). C'est
/// l'équivalent du `@Singleton` d'Android : le repository porte l'état de session maison. Deux
/// instances = `RootModel` et `HomeModel` ne verraient pas la même maison.
@Observable
@MainActor
final class InMemoryHouseRepository: HouseRepository {
    @ObservationIgnored private var houses: [String: House] = [:]
    @ObservationIgnored private var codeGenerator: HouseCodeGenerator
    private(set) var currentHouse: House?

    init(codeGenerator: HouseCodeGenerator = HouseCodeGenerator()) {
        self.codeGenerator = codeGenerator
        let demo = House(id: "lilas", name: "Coloc des Lilas", code: "4827", memberCount: 4)
        houses[demo.code] = demo
    }

    /// Fabrique la maison et la mémorise, SANS la rendre courante (voir `enter(_:)`).
    func createHouse(name: String) async -> House {
        let code = codeGenerator.generate(existing: Set(houses.keys))
        let house = House(id: code, name: name.trimmingCharacters(in: .whitespaces), code: code, memberCount: 1)
        houses[code] = house
        return house
    }

    func joinHouse(code: String) async throws -> House {
        guard let house = houses[code] else { throw HouseError.notFound }
        currentHouse = house
        return house
    }

    func enter(_ house: House) {
        currentHouse = house
    }
}

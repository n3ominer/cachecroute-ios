import Foundation
import Observation

/// Logique du pavé « Rejoindre une maison ». Le morceau le plus riche du TP.
/// Cible de `JoinHouseModelTests`.
///
/// PÉDAGO 1 — toute la logique du code (ajout, suppression, validation, erreur) est ICI, pas dans
/// la vue. On n'utilise jamais le clavier système : ce modèle pilote l'état, le `NumericKeypad`
/// envoie les chiffres. Les 4 états visuels de la maquette (vide / partiel / complet / invalide)
/// sortent tous de ces TROIS propriétés. On ne fait pas 4 écrans.
///
/// PÉDAGO 2 — `isComplete` est CALCULÉE, pas stockée : elle ne peut jamais être désynchronisée du
/// code. Dériver plutôt que dupliquer (la leçon des QCM).
///
/// PÉDAGO 3 — `shakeTrigger: Int`, l'astuce à expliquer lentement. On veut ANIMER une secousse à
/// chaque erreur. Un booléen `shouldShake` ne marche pas : deux erreurs d'affilée le laissent à
/// `true` et l'animation ne se relance pas. Un COMPTEUR change de valeur à chaque erreur ;
/// `.errorShake(trigger)` observe cette variation et rejoue l'animation. On ne veut pas envoyer
/// l'ordre « secoue maintenant » (ce serait un événement) : on change une VALEUR D'ÉTAT et on
/// laisse la vue réagir. C'est ça, le déclaratif.
///
/// PÉDAGO 4 — `private(set)` : la vue LIT `code`, `hasError`, `shakeTrigger`, mais ne peut pas les
/// écrire. C'est le pendant Swift du couple `MutableStateFlow` privé / `StateFlow` public
/// d'Android : une seule porte d'entrée, les méthodes du modèle.
///
/// PÉDAGO 5 — en cas de succès, on ne navigue pas : `joinHouse` rend la maison courante →
/// `RootModel` rebascule vers l'accueil. Navigation pilotée par l'état.
@Observable
@MainActor
final class JoinHouseModel {
    static let codeLength = 4

    @ObservationIgnored private let repository: HouseRepository

    private(set) var code = ""
    private(set) var hasError = false
    private(set) var shakeTrigger = 0

    var isComplete: Bool { code.count == Self.codeLength }

    init(repository: HouseRepository) {
        self.repository = repository
    }

    func onDigit(_ digit: Character) {
        // Décision d'UX, pas technique : le premier chiffre tapé APRÈS une erreur efface tout et
        // repart de zéro. On ne corrige pas un code faux caractère par caractère, on le retape.
        if hasError {
            code = String(digit)
            hasError = false
            return
        }
        if code.count < Self.codeLength {
            code.append(digit)
        }
    }

    func onBackspace() {
        if !code.isEmpty { code.removeLast() }
        hasError = false
    }

    func validate() async {
        guard isComplete else { return }
        do {
            _ = try await repository.joinHouse(code: code)
            // Succès : rien à faire. `currentHouse` a changé, `RootModel` fait le reste.
        } catch {
            hasError = true
            shakeTrigger += 1
        }
    }
}

import Foundation
import Observation

// ╔══════════════════════════════════════════════════════════════════════════════════════════════╗
// ║  ÉTAPE 7 — LE MODÈLE « REJOINDRE »   (étape 8 du live coding Android)                        ║
// ║  Le morceau le plus riche du TP : toute la logique du code à 4 chiffres.                     ║
// ╚══════════════════════════════════════════════════════════════════════════════════════════════╝
//
// RAPPEL — hier, en Kotlin : un `data class JoinHouseUiState(code, error, shakeTrigger)` + un
// `MutableStateFlow` de cet état, et trois méthodes :
//
//     fun onDigit(digit: Char) {
//         val current = _state.value
//         if (current.error) { _state.value = JoinHouseUiState(code = digit.toString()); return }
//         if (current.code.length < CODE_LENGTH) _state.update { it.copy(code = it.code + digit) }
//     }
//     fun onBackspace() { _state.update { it.copy(code = it.code.dropLast(1), error = false) } }
//     fun validate() { … when (repo.joinHouse(code)) { Success -> _joined.send(…) ; NotFound -> error+shake } }
//
// 🧱 TRADUCTION : en Swift, PAS de `data class` d'état ni de `copy()`. Une classe `@Observable`
//    expose directement ses propriétés et le système observe chacune d'elles. On écrit donc TROIS
//    propriétés `private(set)` au lieu d'un objet d'état. Même résultat : la vue lit, elle n'écrit
//    jamais. C'est le pendant Swift du couple `MutableStateFlow` privé / `StateFlow` public.
//
// 🧮 `isComplete` est CALCULÉE (`code.count == codeLength`), pas stockée : jamais désynchronisée.
//
// 🌀 `shakeTrigger: Int` — l'astuce de la séance. On veut ANIMER une secousse à chaque erreur. Un
//    booléen `shouldShake` ne marche pas : deux erreurs d'affilée le laissent à `true` et
//    l'animation ne se relance pas. Un COMPTEUR change de valeur à chaque erreur, et
//    `.errorShake(trigger)` (déjà fourni dans le design system) rejoue l'animation à chaque
//    changement. On ne veut pas envoyer l'ordre « secoue maintenant » — ce serait un événement.
//    On change une VALEUR D'ÉTAT et on laisse la vue réagir. C'est ça, le déclaratif.
//
// 🔄 Le 1ᵉʳ chiffre tapé APRÈS une erreur efface tout et repart de zéro. Décision d'UX, pas
//    technique : on ne corrige pas un code faux caractère par caractère, on le retape.
//
// ❗ `validate()` — ici le `when` exhaustif d'Android devient un `do / catch` :
//        do { _ = try await repository.joinHouse(code: code) } catch { … }
//    En cas de SUCCÈS, il n'y a RIEN à faire : la maison est devenue courante, `RootModel`
//    rebascule vers l'accueil. Navigation pilotée par l'état, pas de `Channel` de sortie.
//
// ✅ Les 4 états visuels de la maquette (vide / partiel / complet / invalide) sortent tous de ces
//    trois propriétés. On ne fait pas 4 écrans.

/// Logique du pavé « Rejoindre une maison ». Cible de `JoinHouseModelTests`.
@Observable
@MainActor
final class JoinHouseModel {

    // TODO(TP-7a) : `static let codeLength = 4`.

    // TODO(TP-7b) : le repository, privé, @ObservationIgnored, reçu à l'init.

    // TODO(TP-7c) : trois propriétés `private(set)` : `code` (String, vide), `hasError` (Bool,
    //               faux), `shakeTrigger` (Int, 0).

    // TODO(TP-7d) : `var isComplete: Bool` — calculée.

    // TODO(TP-7e) : `init(repository: HouseRepository)`.

    // TODO(TP-7f) : `func onDigit(_ digit: Character)` — si `hasError`, repartir à zéro avec ce
    //               seul chiffre et effacer l'erreur ; sinon ajouter le chiffre TANT QUE
    //               `code.count < codeLength`. Piste : `code.append(digit)`.

    // TODO(TP-7g) : `func onBackspace()` — supprimer le dernier chiffre si possible
    //               (`code.removeLast()`, mais seulement si `!code.isEmpty` : sinon ça plante !)
    //               et effacer l'erreur.

    // TODO(TP-7h) : `func validate() async` — sortir si le code n'est pas complet ; sinon appeler
    //               `repository.joinHouse(code:)` dans un `do / catch`. En cas d'échec :
    //               `hasError = true` et `shakeTrigger += 1`.
}

import Foundation

// ╔══════════════════════════════════════════════════════════════════════════════════════════════╗
// ║  ÉTAPE 1 — LE CONTRAT.  C'est l'étape la plus importante du TP : prenez votre temps.         ║
// ║  Équivalent de l'étape 2 du live coding Android (`HouseRepository.kt`).                      ║
// ╚══════════════════════════════════════════════════════════════════════════════════════════════╝
//
// Un protocole = un CONTRAT. Le reste de l'app (modèles, vues, `RootModel`) ne dépendra que de ce
// fichier, jamais de l'implémentation. C'est la règle de dépendance : le jour où la maison vient
// d'un vrai backend, on écrit une 2ᵉ implémentation et on change UNE ligne dans `AppDependencies`.
//
// ───────────────────────────────────────────────────────────────────────────────────────────────
// RAPPEL — le contrat écrit hier en Kotlin :
//
//     interface HouseRepository {
//         fun currentHouse(): Flow<House?>
//         suspend fun createHouse(name: String): House
//         suspend fun joinHouse(code: String): HouseJoinResult
//         fun enter(code: String)
//     }
//
// TRADUCTION Swift — les 4 nuances à comprendre AVANT de taper :
//
//  1. `Flow<House?>`  →  `var currentHouse: House? { get }`
//     Pas besoin de `Flow` en SwiftUI : l'implémentation sera `@Observable`, donc lire cette
//     propriété depuis une vue crée automatiquement l'abonnement. C'est la 3ᵉ source de vérité de
//     `RootModel` : `nil` = aucune maison → écran de choix.
//
//  2. `suspend fun`  →  `func ... async`
//
//  3. `HouseJoinResult` (sealed interface)  →  `async throws -> House`
//     L'idiome Swift : la fonction REND la maison, ou LÈVE `HouseError.notFound`. Le `do/catch`
//     remplace le `when` exhaustif. Même intention, autre grammaire.
//
//  4. `enter(code: String)`  →  `enter(_ house: House)`
//     Différence assumée : une `NavigationStack` iOS transporte n'importe quelle valeur
//     `Hashable`, donc l'écran de succès possède déjà l'objet `House` ; côté Android une route ne
//     transporte que du texte.
// ───────────────────────────────────────────────────────────────────────────────────────────────
//
// ⚠️ LA NUANCE QUI PORTE TOUT LE TP (question posée hier) : si `createHouse` rendait la maison
//    courante tout de suite, que verrait l'utilisateur ? → `currentHouse` deviendrait non-nil,
//    `RootModel` basculerait sur `.home`, et l'écran qui affiche le code ne s'afficherait JAMAIS.
//    D'où la séparation : `createHouse` FABRIQUE, `enter(_:)` ACTIVE. `joinHouse`, lui, active
//    directement — il n'y a pas d'écran intermédiaire.

/// Contrat de la section Maison. Implémentation par défaut : `InMemoryHouseRepository`
/// (avec la maison de démo « Coloc des Lilas » / code 4827).
@MainActor
protocol HouseRepository: AnyObject {

    // TODO(TP-1a) : déclarer la maison courante, en LECTURE SEULE pour l'extérieur.
    //               Un seul mot-clé après le type : `{ get }`.

    // TODO(TP-1b) : déclarer la création. Asynchrone, renvoie la maison créée.
    //               Elle ne rend PAS la maison courante (voir TODO(TP-1d)).

    // TODO(TP-1c) : déclarer « rejoindre par code ». Asynchrone, peut échouer
    //               (`async throws`), renvoie la maison rejointe et la rend courante.

    // TODO(TP-1d) : déclarer l'activation d'une maison déjà connue (celle qu'on vient de créer).
    //               Synchrone, ne renvoie rien.
}

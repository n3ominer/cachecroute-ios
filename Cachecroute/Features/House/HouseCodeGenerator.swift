import Foundation

// ╔══════════════════════════════════════════════════════════════════════════════════════════════╗
// ║  ÉTAPE 2 — LE GÉNÉRATEUR DE CODE  (étape 3 du live coding Android)                           ║
// ╚══════════════════════════════════════════════════════════════════════════════════════════════╝
//
// RAPPEL — hier, en Kotlin :
//
//     class HouseCodeGenerator @Inject constructor(private val random: Random) {
//         fun generate(existingCodes: Set<String>): String {
//             var code: String
//             do {
//                 code = (1..4).joinToString("") { random.nextInt(0, 10).toString() }
//             } while (code in existingCodes)
//             return code
//         }
//     }
//
// 🎲 LA LEÇON : injecter l'aléa, c'est le rendre testable. Avec `Int.random(in: 0...9)` écrit en
//    dur, le code produit serait différent à chaque exécution → aucun test possible. En RECEVANT
//    la source d'aléa, on passe `SystemRandomNumberGenerator()` en production et un générateur à
//    GRAINE dans les tests → suite prévisible. C'est le réflexe « on reçoit, on ne crée pas » de
//    la séance 1, appliqué à une dépendance qu'on ne voyait pas comme telle : le hasard.
//
// 🧰 EN SWIFT, L'ABSTRACTION EXISTE DÉJÀ : `RandomNumberGenerator` est un protocole de la
//    bibliothèque standard. On n'écrit rien, on s'en sert. Sa seule exigence :
//    `mutating func next() -> UInt64`. Pour obtenir un chiffre : `rng.next() % 10`.
//
// ⚠️ DEUX PIÈGES SWIFT SUR CE FICHIER :
//    • `any RandomNumberGenerator` : le mot-clé `any` est obligatoire pour stocker « n'importe
//      quel type conforme au protocole » (existentiel).
//    • `mutating` : tirer un nombre fait AVANCER l'état interne du générateur. Une méthode de
//      `struct` qui modifie un champ doit le déclarer. Sans `mutating`, le compilateur refuse —
//      Kotlin ne vous le demandait pas, Swift est explicite.
//
// 💡 La boucle : on régénère tant que le code est déjà pris. 10 000 codes possibles pour 4 colocs,
//    la collision est improbable — mais la garantie « pas de doublon » est dans le domaine, pas
//    dans l'espoir. L'équivalent du `do { } while (…)` de Kotlin s'écrit `repeat { } while …`.

/// Génère un code d'invitation à 4 chiffres, **sans doublon** avec les codes existants.
struct HouseCodeGenerator {

    // TODO(TP-2a) : stocker la source d'aléa, privée, de type `any RandomNumberGenerator`.

    // TODO(TP-2b) : un `init` qui REÇOIT la source d'aléa, avec
    //               `SystemRandomNumberGenerator()` comme valeur par défaut
    //               (= « en production, prends le vrai hasard »).

    // TODO(TP-2c) : `mutating func generate(existing: Set<String>) -> String`
    //               Produire 4 chiffres (`rng.next() % 10`) et BOUCLER tant que le code est déjà
    //               dans `existing`. Renvoyer le code.
    //               Piste : `(0..<4).map { _ in String(rng.next() % 10) }.joined()`
}

import Foundation

/// Génère un code d'invitation à 4 chiffres, **sans doublon** avec les codes existants.
///
/// PÉDAGO — injecter l'aléa, c'est le rendre testable. Avec `Int.random(in:)` écrit en dur, le code
/// produit serait différent à chaque exécution : aucun test possible. En RECEVANT la source d'aléa,
/// on passe `SystemRandomNumberGenerator()` en production et un générateur à GRAINE dans les tests
/// → suite prévisible, on peut affirmer « même graine ⇒ même code ».
///
/// `RandomNumberGenerator` est un protocole de la bibliothèque standard : Swift nous fournit
/// l'abstraction, on n'a rien à écrire. C'est l'équivalent exact de l'injection de `Random` côté
/// Android, et le même réflexe que « on reçoit, on ne crée pas » de la séance 1.
///
/// `mutating func` : tirer un nombre fait AVANCER l'état interne du générateur. Une `struct` doit
/// déclarer qu'une méthode modifie ses champs — le compilateur Swift est explicite là où Kotlin
/// laisse faire.
struct HouseCodeGenerator {
    private var rng: any RandomNumberGenerator

    init(rng: any RandomNumberGenerator = SystemRandomNumberGenerator()) {
        self.rng = rng
    }

    mutating func generate(existing: Set<String>) -> String {
        var code: String
        repeat {
            code = (0..<4).map { _ in String(rng.next() % 10) }.joined()
        } while existing.contains(code)
        return code
    }
}

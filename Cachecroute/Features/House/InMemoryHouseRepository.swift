import Foundation
import Observation

// ╔══════════════════════════════════════════════════════════════════════════════════════════════╗
// ║  ÉTAPE 3 — L'IMPLÉMENTATION MOCKÉE  (étape 4 du live coding Android)                         ║
// ╚══════════════════════════════════════════════════════════════════════════════════════════════╝
//
// Tout est en mémoire, donc tout disparaît au redémarrage — et c'est assumé. Ce qui compte, c'est
// que ce soit derrière le MÊME protocole qu'un vrai backend. Le jour où on branche Firestore,
// rien d'autre ne bouge dans l'app. C'est le pendant du `FakeAuthService` de la séance 1.
//
// RAPPEL — hier, en Kotlin :
//
//     @Singleton
//     class InMemoryHouseRepository @Inject constructor(
//         private val codeGenerator: HouseCodeGenerator,
//     ) : HouseRepository {
//         private val houses = mutableMapOf<String, House>()
//         private val current = MutableStateFlow<House?>(null)
//
//         init { val demo = House("lilas", "Coloc des Lilas", "4827", 4); houses[demo.code] = demo }
//
//         override fun currentHouse(): Flow<House?> = current.asStateFlow()
//
//         override suspend fun createHouse(name: String): House { … }      // fabrique, n'active pas
//         override suspend fun joinHouse(code: String): HouseJoinResult { … }
//         override fun enter(code: String) { current.value = houses[code] ?: return }
//     }
//
// 🏠 LES TROIS ÉQUIVALENCES À COMPRENDRE :
//
//    Android                                  iOS
//    ───────────────────────────────────────  ──────────────────────────────────────────────────
//    `MutableStateFlow<House?>` privé         `private(set) var currentHouse: House?` + @Observable
//    + `StateFlow` public                     (une écriture ici fait recomposer les vues abonnées)
//    `@Singleton`                             une seule instance, fabriquée dans `AppDependencies`
//    `mutableMapOf<String, House>()`          `[String: House]`
//
// 👀 `@ObservationIgnored` : à mettre sur `houses` et `codeGenerator`. Ce sont des détails
//    internes, personne ne doit s'y abonner. On n'expose à l'observation que ce qui pilote l'UI.
//
// 🎯 La maison de DÉMO pré-remplie dans l'`init` est un choix pédagogique : « Rejoindre » est
//    démontrable immédiatement, sans avoir créé une maison avant.
//    → `House(id: "lilas", name: "Coloc des Lilas", code: "4827", memberCount: 4)`
//
// 🧪 Le test `creerPuisEntrerRendLaMaisonCourante` (fichier fourni) vérifie précisément que
//    `createHouse` NE rend PAS la maison courante. Relisez-le avant d'écrire la méthode.

/// Implémentation EN MÉMOIRE de la section Maison (pas de backend dans le périmètre du cours).
/// Contient la maison de démonstration « Coloc des Lilas » (code 4827).
@Observable
@MainActor
final class InMemoryHouseRepository: HouseRepository {

    // TODO(TP-3a) : le dictionnaire des maisons connues, indexé par code. Privé + @ObservationIgnored.

    // TODO(TP-3b) : le générateur de code, reçu à l'init. Privé + @ObservationIgnored.
    //               Attention : ses méthodes sont `mutating`, donc il faut un `var`, pas un `let`.

    // TODO(TP-3c) : `private(set) var currentHouse: House?` — la SEULE propriété observable.
    //               Pourquoi `private(set)` ? Pour que personne, hors de cette classe, ne puisse
    //               changer la maison courante sans passer par `joinHouse` ou `enter`.

    // TODO(TP-3d) : l'`init` reçoit un `HouseCodeGenerator` (valeur par défaut :
    //               `HouseCodeGenerator()`) et enregistre la maison de démo dans `houses`.

    // TODO(TP-3e) : `createHouse(name:)` — générer un code (en passant `Set(houses.keys)` pour
    //               éviter les doublons), fabriquer la `House`, l'enregistrer, la RENVOYER.
    //               Sans la rendre courante ! Nettoyer le nom avec
    //               `name.trimmingCharacters(in: .whitespaces)`.

    // TODO(TP-3f) : `joinHouse(code:)` — chercher la maison ; absente → `throw HouseError.notFound` ;
    //               sinon la rendre courante et la renvoyer.
    //               Piste : `guard let house = houses[code] else { throw … }`

    // TODO(TP-3g) : `enter(_:)` — rendre la maison courante.
}

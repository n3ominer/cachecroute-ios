import Foundation
import Observation

// ╔══════════════════════════════════════════════════════════════════════════════════════════════╗
// ║  ÉTAPE 5 — LE MODÈLE « CRÉER »  (étape 6 du live coding Android)                             ║
// ╚══════════════════════════════════════════════════════════════════════════════════════════════╝
//
// En SwiftUI, le « ViewModel » s'appelle juste un modèle : une classe `@Observable` que la vue
// possède. Pas de `ViewModel()` à hériter, pas de `viewModelScope` : la vue lance les `Task`.
//
// RAPPEL — hier, en Kotlin :
//
//     @HiltViewModel
//     class CreateHouseViewModel @Inject constructor(private val houseRepository: HouseRepository) : ViewModel() {
//         private val _name = MutableStateFlow("")
//         val name: StateFlow<String> = _name.asStateFlow()
//         private val _created = Channel<House>(Channel.BUFFERED)
//         val created: Flow<House> = _created.receiveAsFlow()
//
//         fun onNameChange(value: String) { _name.value = value.take(MAX_NAME) }
//         fun createHouse() { … viewModelScope.launch { _created.send(repo.createHouse(name)) } }
//         companion object { const val MAX_NAME = 30 }
//     }
//
// 📬 LA GROSSE DIFFÉRENCE : PAS DE `Channel` ICI.
//    Côté Android, « maison créée → va à l'écran succès » était un ÉVÉNEMENT ponctuel, donc un
//    `Channel` (un état `House?` aurait relancé la navigation au retour sur l'écran).
//    En SwiftUI, `create()` est une fonction `async` qui RETOURNE la maison :
//        Task { if let house = await model.create() { onCreated(house) } }
//    L'événement, c'est le retour de la fonction. Plus simple, et impossible à rejouer par erreur.
//
// ✂️ LA TRONCATURE À 30 : `_name.value = value.take(MAX_NAME)` côté Kotlin. En Swift, on utilise
//    un observateur de propriété `didSet` :
//        var name = "" { didSet { if name.count > Self.maxName { name = String(name.prefix(…)) } } }
//    Nuance d'UX à ne pas manquer : on TRONQUE, on ne REFUSE pas. Si on refusait, coller un nom de
//    40 caractères ne ferait rien du tout et l'utilisateur croirait l'app cassée.
//    (Oui, réaffecter `name` dans son propre `didSet` est autorisé en Swift et ne boucle pas.)
//
// 🧮 `canCreate` est une propriété CALCULÉE (`var canCreate: Bool { … }`), pas stockée : elle ne
//    peut jamais être désynchronisée du nom. On dérive, on ne duplique pas.
//    La vue ne connaît pas la règle des 30 caractères — elle affiche `name.count / maxName`.

/// Écran « Créer une maison » : nom (max 30 caractères) puis création → renvoie la maison créée.
@Observable
@MainActor
final class CreateHouseModel {

    // TODO(TP-5a) : `static let maxName = 30` (l'équivalent du `companion object`).

    // TODO(TP-5b) : le repository, privé, `@ObservationIgnored`, reçu à l'init.

    // TODO(TP-5c) : `var name = ""` avec un `didSet` qui tronque à `maxName`.

    // TODO(TP-5d) : `var canCreate: Bool` — vrai si le nom, débarrassé de ses espaces, n'est pas
    //               vide. Piste : `name.trimmingCharacters(in: .whitespaces).isEmpty`.

    // TODO(TP-5e) : `init(repository: HouseRepository)`.

    // TODO(TP-5f) : `func create() async -> House?` — si `canCreate` est faux, renvoyer `nil` ;
    //               sinon déléguer au repository et renvoyer la maison.
    //               Piste : `guard canCreate else { return nil }`
}

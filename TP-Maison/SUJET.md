# TP iOS — La feature « Maison » (2 h)

> **Projet** : CacheCroûte (iOS / SwiftUI) — branche `feature/house-creation`
> **Point de départ** : l'app démarre, l'onboarding et la connexion marchent (compte de démo
> `demo@cachecrout.app` / `motdepasse1`). Une fois connecté, vous arrivez sur **« Votre maison »**.
> **Les deux boutons ne font rien.** C'est normal : tout ce qu'il y a derrière, c'est vous.
> **À la fin** : créer une maison (code à 4 chiffres, copiable, partageable) ou en rejoindre une au
> pavé numérique (code de démo **4827**), et atterrir sur l'accueil qui affiche le nom et le code.

---

## Ce qu'on fait aujourd'hui

Hier, en Android, on a écrit **la même feature en Kotlin** : le domaine, le repository, le câblage,
puis les trois ViewModels. Aujourd'hui vous **reprenez cette logique et vous l'adaptez à Swift**.

Ce n'est pas de la traduction mot à mot : à chaque étape, une ou deux idées changent de forme
(`Flow` → `@Observable`, `sealed interface` → `throws`, `Channel` → valeur de retour, Hilt →
câblage explicite). **Ces différences sont le vrai sujet du TP.** Les commentaires en tête de
chaque fichier vous rappellent le code Kotlin d'hier, puis expliquent la nuance Swift.

> **On ne dessine aucun pixel aujourd'hui.** Le design system (boutons, champs, pavé numérique,
> tuiles de code, secousse d'erreur) est celui de la séance 1 ; les quatre écrans vous sont
> fournis. Vous codez une **feature** : domaine, données, état, navigation.

---

## La carte au tableau

```
Choix maison ──┬─ Créer ─→ Nom ─→ Maison créée (code) ─→ [enter] ─→ Accueil
               └─ Rejoindre ─→ pavé 4 chiffres ─→ [joinHouse] ─→ Accueil

RootModel combine 3 sources : onboarding + session + MAISON
   connecté && maison == nil → .house        connecté && maison != nil → .home
```

**Le point d'architecture de la séance** (celui d'hier, posé en question) : `createHouse`
**ne rend pas** la maison courante. C'est `enter(_:)` qui le fait, au clic sur « Accéder au stock ».
Sinon la maison deviendrait courante dès sa création, `RootModel` basculerait sur `.home`, et
l'écran de succès — celui qui affiche le code — **ne s'afficherait jamais**.

---

## Où est quoi

| Fichier | État | Étape |
|---|---|---|
| `Features/House/House.swift` | ✅ fourni (lisez-le) | — |
| `Features/House/HouseChoiceView.swift` | ✅ fourni | — |
| `Features/House/HouseRepository.swift` | 🛠 **à écrire** | 1 |
| `Features/House/HouseCodeGenerator.swift` | 🛠 **à écrire** | 2 |
| `Features/House/InMemoryHouseRepository.swift` | 🛠 **à écrire** | 3 |
| `App/AppDependencies.swift` | 🛠 une ligne | 4 |
| `Features/House/CreateHouseModel.swift` | 🛠 **à écrire** | 5 |
| `Features/House/HouseCreatedModel.swift` | 🛠 **à écrire** | 6 |
| `Features/House/JoinHouseModel.swift` | 🛠 **à écrire** | 7 |
| `TP-Maison/A-COPIER/HouseTests.swift` | ✅ fourni, à copier | 7 bis |
| `App/RootModel.swift` | 🛠 deux lignes | 8 |
| `App/AppRootView.swift` + les 3 vues | 🛠 + ✅ fournies | 9 |
| `Features/Home/HomeModel.swift` + `HomeView.swift` | 🛠 deux ajouts | 9 |

Chaque fichier à écrire contient, en tête, **le rappel du code Kotlin d'hier**, la traduction Swift
commentée, puis des `TODO(TP-…)` numérotés. Suivez-les dans l'ordre.

> 🎁 **Le réflexe Xcode** : ce projet utilise des *dossiers synchronisés*. Pour ajouter un fichier,
> glissez-le simplement dans le bon dossier du Finder (ou créez-le dans Xcode) : il est ajouté à la
> cible tout seul. Pas de case à cocher, pas de `.pbxproj` à toucher.

---

## Déroulé (indicatif)

| | Étape | Durée |
|---|---|---|
| 0 | Prise en main : lancer, se connecter, cliquer sur les deux cartes (rien ne se passe) | 5 min |
| 1 | `HouseRepository` — **le contrat** | 15 min |
| 2 | `HouseCodeGenerator` — injecter le hasard | 10 min |
| 3 | `InMemoryHouseRepository` — l'implémentation mockée | 20 min |
| 4 | `AppDependencies` — la cascade de dépendances | 5 min |
| 5 | `CreateHouseModel` | 10 min |
| 6 | `HouseCreatedModel` | 5 min |
| 7 | `JoinHouseModel` — le plus riche | 20 min |
| 7bis | **Point de contrôle** : copier les tests, ⌘U tout vert | 10 min |
| 8 | `RootModel` — la garde de navigation | 5 min |
| 9 | Le flux `NavigationStack`, les 3 vues fournies, et l'accueil | 15 min |

**Jalon à mi-parcours (après l'étape 4)** : rien ne change à l'écran, et c'est normal — vous avez
écrit la logique, personne ne la consomme encore. Si ça compile, vous êtes à l'heure.

---

## Étape 0 — Prise en main (5 min)

1. Ouvrez `Cachecroute.xcodeproj`, lancez (⌘R) sur un simulateur iPhone.
2. Connectez-vous avec `demo@cachecrout.app` / `motdepasse1`.
3. Vous arrivez sur **« Votre maison »**. Cliquez sur les deux cartes : rien.
4. Lancez les tests (⌘U) : **18 tests verts**. C'est votre point de départ sain.
5. Ouvrez `Features/House/` et lisez `House.swift` puis `HouseChoiceView.swift`.

**Question à vous poser tout de suite** (on y répond à l'étape 9) : la vue `HouseChoiceView` reçoit
deux fermetures `onCreate` / `onJoin`. Pourquoi ne reçoit-elle pas directement le repository ?

---

## Étape 1 — `HouseRepository` : le contrat (15 min)

**C'est l'étape la plus importante du TP. Prenez le temps.** Tout le reste dépend de la forme que
vous donnez à ces quatre membres.

Ouvrez `Features/House/HouseRepository.swift` et suivez `TODO(TP-1a)` → `TODO(TP-1d)`.

Les quatre traductions à comprendre AVANT de taper :

| Kotlin (hier) | Swift (aujourd'hui) | Pourquoi |
|---|---|---|
| `fun currentHouse(): Flow<House?>` | `var currentHouse: House? { get }` | l'implémentation sera `@Observable` : lire la propriété depuis une vue suffit à s'y abonner |
| `suspend fun createHouse(name): House` | `func createHouse(name: String) async -> House` | `suspend` → `async` |
| `suspend fun joinHouse(code): HouseJoinResult` | `func joinHouse(code: String) async throws -> House` | le `sealed interface` devient `throws` : on rend la maison ou on lève `HouseError.notFound` |
| `fun enter(code: String)` | `func enter(_ house: House)` | iOS transporte l'objet dans la route (`House` est `Hashable`), Android ne transportait que du texte |

✅ **Vérif** : ⌘B compile (le projet compile toujours, même avec un protocole vide).

---

## Étape 2 — `HouseCodeGenerator` : injecter le hasard (10 min)

`Features/House/HouseCodeGenerator.swift`, `TODO(TP-2a)` → `TODO(TP-2c)`.

Hier on injectait un `Random` pour pouvoir écrire `Random(42)` dans les tests. En Swift,
l'abstraction existe déjà : **`RandomNumberGenerator`**, un protocole de la bibliothèque standard.
Un chiffre s'obtient avec `rng.next() % 10`.

Deux pièges Swift, les deux premiers de la journée :

- `any RandomNumberGenerator` — le mot-clé `any` est **obligatoire** pour stocker « n'importe quel
  type conforme à ce protocole ».
- `mutating` — tirer un nombre **fait avancer** l'état du générateur. Une méthode de `struct` qui
  modifie un champ doit le déclarer. Le compilateur vous le rappellera (lisez le message, il dit
  exactement quoi faire).

Et l'équivalent du `do { … } while (…)` de Kotlin s'écrit **`repeat { … } while …`**.

---

## Étape 3 — `InMemoryHouseRepository` (20 min)

`Features/House/InMemoryHouseRepository.swift`, `TODO(TP-3a)` → `TODO(TP-3g)`.

Les trois équivalences :

| Android | iOS |
|---|---|
| `MutableStateFlow<House?>` privé + `StateFlow` public | `private(set) var currentHouse: House?` dans une classe `@Observable` |
| `@Singleton` | une seule instance, fabriquée dans `AppDependencies` |
| `mutableMapOf<String, House>()` | `[String: House]` |

`@ObservationIgnored` sur `houses` et `codeGenerator` : ce sont des détails internes, personne ne
doit s'y abonner. On n'expose à l'observation **que ce qui pilote l'interface**.

⚠️ `codeGenerator` doit être un `var` et pas un `let` : ses méthodes sont `mutating`.

🎯 La maison de démo (`"Coloc des Lilas"`, code `4827`, 4 membres) est enregistrée dans l'`init` :
sans elle, « Rejoindre » ne serait pas démontrable avant d'avoir créé une maison.

---

## Étape 4 — `AppDependencies` : la cascade (5 min)

`App/AppDependencies.swift`, `TODO(TP-4)`. Rendez le câblage explicite :

```
HouseRepository  ←  InMemoryHouseRepository  ←  HouseCodeGenerator  ←  RandomNumberGenerator
  (le protocole)        (l'implémentation)        (le générateur)         (la source d'aléa)
```

Hier, Hilt remontait cette chaîne tout seul à partir des `@Inject` ; ici on l'écrit à la main — et
c'est tout l'intérêt : elle tient sur une ligne, lisible, sans génération de code.

**Question** : pourquoi une seule instance pour toute l'app ? (La réponse est dans le fichier.)

**Compilez.** Rien n'a changé à l'écran. C'est normal, et c'est la preuve que le socle est sain.

---

## Étape 5 — `CreateHouseModel` (10 min)

`Features/House/CreateHouseModel.swift`, `TODO(TP-5a)` → `TODO(TP-5f)`.

En SwiftUI, le « ViewModel » est juste une classe `@Observable` que la vue possède : pas de classe
`ViewModel` à hériter, pas de `viewModelScope` (c'est la vue qui lance les `Task`).

📬 **La grosse différence avec hier : pas de `Channel`.** « Maison créée → va à l'écran succès »
était un événement ponctuel côté Android. Ici, `create()` est `async` et **retourne** la maison :

```swift
Task { if let house = await model.create() { onCreated(house) } }
```

L'événement, c'est le retour de la fonction. Impossible à rejouer par erreur.

✂️ **La troncature à 30 caractères** se fait avec un observateur de propriété `didSet`. On
**tronque**, on ne **refuse** pas : refuser ferait croire à l'utilisateur que coller un nom long
« ne marche pas ».

---

## Étape 6 — `HouseCreatedModel` (5 min)

`Features/House/HouseCreatedModel.swift`. Trois lignes utiles — et la clé de voûte du parcours :
c'est ici que la maison devient courante, donc ici que l'app bascule vers l'accueil.

---

## Étape 7 — `JoinHouseModel` (20 min)

`Features/House/JoinHouseModel.swift`, `TODO(TP-7a)` → `TODO(TP-7h)`. Le morceau le plus riche.

Hier : un `data class JoinHouseUiState(code, error, shakeTrigger)` dans un `MutableStateFlow`, et
des `copy()`. **En Swift, pas de `data class` d'état ni de `copy()`** : une classe `@Observable`
expose directement ses propriétés, et le système observe chacune d'elles. Vous écrivez donc
**trois propriétés `private(set)`** au lieu d'un objet d'état.

Les trois décisions à ne pas rater :

1. `isComplete` est **calculée**, pas stockée — jamais désynchronisée du code.
2. `shakeTrigger` est un **compteur**, pas un booléen. Un booléen resterait à `true` après deux
   erreurs d'affilée et l'animation ne se relancerait pas. On change une **valeur d'état**, la vue
   réagit. (On n'envoie pas l'ordre « secoue maintenant » : ce serait un événement.)
3. Le premier chiffre tapé **après une erreur** efface tout et repart de zéro. Décision d'UX : on
   ne corrige pas un code faux caractère par caractère, on le retape.

⚠️ `code.removeLast()` **plante** sur une chaîne vide. Protégez-vous.

Le `when` exhaustif d'hier devient un `do / catch`. En cas de succès : **rien à faire** — la maison
est devenue courante, le reste suit tout seul.

---

## Étape 7 bis — Point de contrôle : les tests (10 min)

Glissez `TP-Maison/A-COPIER/HouseTests.swift` dans `CachecrouteTests/`, puis ⌘U.

**Objectif : 35 tests verts.** Si l'un échoue, lisez-le : il vous dit précisément ce qui manque.
Le plus instructif est `creerPuisEntrerRendLaMaisonCourante` — il vérifie que `createHouse` ne rend
**pas** la maison courante.

---

## Étape 8 — `RootModel` : la garde de navigation (5 min)

`App/RootModel.swift`, `TODO(TP-8)`. Remplacez le `return .house` forcé par les deux vraies lignes :

```swift
if houseRepository.currentHouse == nil { return .house }
return .home
```

Tableau de vérité complet :

| onboarding | session | maison | → |
|---|---|---|---|
| pas prêt / splash | — | — | `.loading` |
| non vu | — | — | `.onboarding` |
| vu | déconnecté | — | `.auth` |
| vu | connecté | aucune | `.house` |
| vu | connecté | une | `.home` |

💡 Remarquez ce qu'on vient de gagner : **aucun écran n'appelle « navigue vers l'accueil »**.
`enter(_:)` et `joinHouse(code:)` changent une valeur, et cette propriété décide. C'est le
`popUpTo(0)` d'Android, en gratuit, sans pile à purger.

---

## Étape 9 — Le flux de navigation + les vues (15 min)

1. Glissez les trois vues de `TP-Maison/A-COPIER/` dans `Cachecroute/Features/House/` :
   `CreateHouseView.swift`, `HouseCreatedView.swift`, `JoinHouseView.swift`.
2. Ouvrez `App/AppRootView.swift` : le squelette de `HouseRoute` et de `HouseFlowView` est en
   commentaire en bas du fichier (`TODO(TP-9)`). Décommentez, puis branchez `HouseFlowView` dans
   le `case .house`.
3. **L'accueil** : pour qu'il affiche le nom et le code, `HomeModel` doit recevoir le
   `houseRepository` et exposer `var house: House? { houseRepository.currentHouse }`, et `HomeView`
   doit le lui passer et l'afficher. Deux petits ajouts, et c'est la preuve visible que tout le
   circuit fonctionne. (Corrigé : `TP-Maison/CORRIGE/Home/`.)

Côté Android il fallait un `Routes.kt`, un `NavHost`, trois `composable(...)`, des arguments de
route encodés en texte et un `popUpTo`. Ici : **un `enum Hashable` et une `NavigationStack`**. Un
cas d'enum peut transporter une valeur (`case created(House)`) — c'est une route à arguments, sans
sérialisation. C'est pour ça que `House` est `Hashable`.

---

## C'est fini quand…

- [ ] ⌘U : **35 tests verts**
- [ ] Je me connecte → « Votre maison »
- [ ] « Créer une maison » → je tape un nom → je vois un code à 4 chiffres → « Accéder au stock »
      m'emmène à l'accueil, qui affiche le nom et le code
- [ ] « Rejoindre une maison » → `4827` → j'atterris sur l'accueil, « Coloc des Lilas »
- [ ] Un code faux (`0000`) → les tuiles passent au rouge **et tremblent**, et le chiffre suivant
      repart de zéro
- [ ] Je me déconnecte, je me reconnecte → je retombe sur ma maison (l'état vit dans le repository)

### Bonus (si vous avez fini en avance)

1. Un bouton « Quitter la maison » : ajoutez `leave()` au protocole, et regardez le compilateur
   vous lister exactement les endroits à compléter. C'est ça, l'intérêt d'un contrat.
2. `memberCount` : l'incrémenter quand quelqu'un rejoint, l'afficher sur l'accueil.
3. Faire **survivre la maison au redémarrage** : une 2ᵉ implémentation du protocole qui écrit dans
   `UserDefaults`. Une seule ligne change dans `AppDependencies` — et rien d'autre dans l'app.
   C'est la démonstration que la règle de dépendance tient.

---

## Si vous êtes bloqué

1. **Lisez le message du compilateur Swift en entier** : il propose très souvent le correctif exact
   (`add 'mutating'`, `add 'any'`, `did you mean…`).
2. **Relisez le test qui échoue** : c'est la spécification.
3. Le corrigé complet est dans `TP-Maison/CORRIGE/` — mais regardez-le **après** avoir essayé, et
   fichier par fichier, pas en bloc. Ce que vous retiendrez, ce sont les erreurs que vous aurez
   faites, pas le code que vous aurez recopié.

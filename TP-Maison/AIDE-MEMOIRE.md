# Aide-mémoire Kotlin → Swift (feature « Maison »)

Les équivalences dont vous avez besoin aujourd'hui, et rien d'autre.

## Les types

| Kotlin | Swift |
|---|---|
| `data class House(val id: String, …)` | `struct House: Equatable, Hashable { let id: String; … }` |
| `interface HouseRepository { … }` | `protocol HouseRepository: AnyObject { … }` |
| `class X : HouseRepository` | `final class X: HouseRepository` |
| `sealed interface R { Success ; NotFound }` | `enum HouseError: Error { case notFound }` + `throws` |
| `object` / `companion object` | `static let` / `static func` |
| `mutableMapOf<String, House>()` | `[String: House]()` |
| `Set<String>` | `Set<String>` |
| `val` / `var` | `let` / `var` |
| `House?` | `House?` |

## L'état observable

| Android | iOS |
|---|---|
| `private val _x = MutableStateFlow(v)` + `val x: StateFlow = _x.asStateFlow()` | `private(set) var x = v` dans une classe `@Observable` |
| `_state.update { it.copy(code = …) }` | `code = …` (on écrit la propriété directement) |
| `data class UiState(...)` | souvent inutile : les propriétés de la classe `@Observable` suffisent |
| champ qu'on ne veut pas exposer | `@ObservationIgnored private var …` |
| `combine(a, b, c) { … }` | une `var` calculée qui lit les trois sources |

## L'asynchrone

| Kotlin | Swift |
|---|---|
| `suspend fun f(): T` | `func f() async -> T` |
| `suspend fun f(): Result` (échec possible) | `func f() async throws -> T` |
| `viewModelScope.launch { … }` | `Task { … }` (lancé par la vue) |
| `when (result) { Success -> … ; NotFound -> … }` | `do { try await … } catch { … }` |
| `Channel` pour un événement ponctuel | une valeur de **retour** de fonction `async` |

## Le quotidien

| Kotlin | Swift |
|---|---|
| `s.take(30)` | `String(s.prefix(30))` |
| `s.trim()` | `s.trimmingCharacters(in: .whitespaces)` |
| `s.dropLast(1)` | `s.removeLast()` ⚠️ plante si vide — testez `!s.isEmpty` |
| `s + c` | `s.append(c)` |
| `s.length` | `s.count` |
| `s.isEmpty()` | `s.isEmpty` (sans parenthèses) |
| `map[k] ?: return null` | `guard let v = map[k] else { return nil }` |
| `do { … } while (cond)` | `repeat { … } while cond` |
| `(1..4).joinToString("") { … }` | `(0..<4).map { _ in … }.joined()` |
| `if (x == null) …` | `if x == nil …` |
| `random.nextInt(0, 10)` | `rng.next() % 10` (avec `any RandomNumberGenerator`) |

## Les mots-clés Swift qui surprennent

- **`any`** — devant un type-protocole stocké : `var rng: any RandomNumberGenerator`.
- **`mutating`** — méthode de `struct` qui modifie un champ. Les classes n'en ont pas besoin.
- **`private(set)`** — lisible partout, modifiable seulement ici. Le `StateFlow` public + flux
  mutable privé d'Android, en un mot.
- **`guard … else { return }`** — la sortie anticipée. Plus lisible qu'un `if` inversé.
- **`didSet`** — « après chaque écriture de cette propriété, fais ceci ».
- **`@MainActor`** — « tout ça tourne sur le thread principal ». Le compilateur le vérifie.
- **`_x = State(initialValue: …)`** — la seule façon d'initialiser un `@State` dans un `init`.

## L'injection de dépendances

| Hilt | SwiftUI |
|---|---|
| `@Module` + `@Binds` / `@Provides` | `AppDependencies` : on écrit le câblage à la main |
| `@Inject constructor(…)` | un `init(…)` normal |
| `@Singleton` | une seule instance créée dans `AppDependencies` |
| `by hiltViewModel()` | `@State private var model` + `init` qui le fabrique |
| le graphe est généré | le graphe est **le fichier que vous lisez** |

## La navigation

| Android | iOS |
|---|---|
| `NavHost` + `composable("route/{arg}")` | `NavigationStack(path:)` + `navigationDestination(for:)` |
| arguments de route encodés en texte | `enum Route: Hashable { case created(House) }` — la valeur voyage telle quelle |
| `navController.navigate("x")` | `path.append(.x)` |
| `popUpTo(0) { inclusive = true }` | rien à faire : l'état change, la branche est remplacée |

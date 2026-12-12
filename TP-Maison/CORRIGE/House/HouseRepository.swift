import Foundation

/// Contrat de la section Maison. Implémentation par défaut : `InMemoryHouseRepository`
/// (avec la maison de démo « Coloc des Lilas » / code 4827).
///
/// PÉDAGO 1 — pourquoi un protocole ? Le reste de l'app (modèles, vues, `RootModel`) ne dépend
/// que de CE fichier. Le jour où la maison vient d'un vrai backend, on écrit une deuxième
/// implémentation et on change UNE ligne dans `AppDependencies`. Règle de dépendance respectée.
///
/// PÉDAGO 2 — `currentHouse` remplace le `Flow<House?>` d'Android. Pas besoin de `Flow` ici :
/// l'implémentation est `@Observable`, donc lire `repository.currentHouse` depuis une vue ou une
/// propriété calculée crée automatiquement l'abonnement. C'est la 3ᵉ source de vérité de
/// `RootModel` : `nil` = pas de maison → écran de choix.
///
/// PÉDAGO 3 — la nuance qui porte toute la séance : `createHouse` FABRIQUE la maison mais ne
/// l'« active » pas. Sinon `currentHouse` deviendrait non-nil tout de suite, `RootModel`
/// basculerait sur `.home`, et l'écran qui affiche le code ne s'afficherait JAMAIS. C'est
/// `enter(_:)` qui active, au clic sur « Accéder au stock ». `joinHouse`, lui, active directement :
/// il n'y a pas d'écran intermédiaire.
///
/// ⚠️ Différence assumée avec Android : ici `enter(_ house: House)` prend l'OBJET, alors qu'Android
/// prend `enter(code: String)`. Raison : une `NavigationStack` iOS transporte n'importe quelle
/// valeur `Hashable`, donc l'écran de succès possède déjà la `House` ; côté Android une route ne
/// transporte que du texte.
@MainActor
protocol HouseRepository: AnyObject {
    /// Maison courante, observable : `nil` = aucune maison choisie.
    var currentHouse: House? { get }

    /// Crée une maison et génère son code. Ne la rend PAS courante (voir `enter(_:)`).
    func createHouse(name: String) async -> House

    /// Rejoint une maison par son code à 4 chiffres, et la rend courante en cas de succès.
    /// Lève `HouseError.notFound` si le code ne correspond à rien.
    func joinHouse(code: String) async throws -> House

    /// Rend courante une maison déjà connue (celle qu'on vient de créer).
    func enter(_ house: House)
}

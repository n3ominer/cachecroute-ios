import Foundation

/// Une maison (foyer partagé). `code` = code d'invitation à 4 chiffres.
///
/// PÉDAGO : `Hashable` pour pouvoir transporter une `House` comme valeur de route typée dans la
/// `NavigationStack` (l'équivalent iOS d'une route à arguments d'Android).
struct House: Equatable, Hashable, Identifiable {
    let id: String
    let name: String
    let code: String
    var memberCount: Int = 1
}

/// Erreur de la section maison.
///
/// PÉDAGO — la différence de langage à expliquer : côté Android on a écrit un
/// `sealed interface HouseJoinResult { Success(house) ; NotFound }` et le ViewModel faisait un
/// `when` exhaustif. En Swift l'idiome est `async throws` : la fonction REND la maison en cas de
/// succès, ou LÈVE une erreur. Le `do { } catch { }` joue le rôle du `when`. Même intention
/// (fermer l'ensemble des issues), deux grammaires.
enum HouseError: Error, Equatable {
    case notFound
}

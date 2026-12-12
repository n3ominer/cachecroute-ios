import Foundation
import Observation

/// ViewModel de l'accueil (placeholder). Fournit le pseudo, la maison courante, et la déconnexion.
///
/// PÉDAGO : `displayName` est un instantané (le pseudo ne change pas pendant la session) ; `house`
/// est lue EN DIRECT sur le repository observable — si la maison changeait, l'accueil se mettrait à
/// jour tout seul. La déconnexion efface la session → `RootModel` rebascule vers la connexion.
@Observable
@MainActor
final class HomeModel {
    @ObservationIgnored private let authService: AuthService
    @ObservationIgnored private let houseRepository: HouseRepository

    init(authService: AuthService, houseRepository: HouseRepository) {
        self.authService = authService
        self.houseRepository = houseRepository
    }

    var displayName: String? {
        authService.currentUser?.pseudo ?? authService.currentUser?.email
    }

    var house: House? { houseRepository.currentHouse }

    func signOut() {
        authService.signOut()
    }
}
